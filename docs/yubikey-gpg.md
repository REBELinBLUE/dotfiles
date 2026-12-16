# Setting up GPG keys on a YubiKey

> [!NOTE]
> Mostly not needed any more: git signing and SSH now use SSH keys from 1Password, not GPG keys on the YubiKey. Only needed for GPG itself (signing or encrypting files). Kept for reference.

Steps for creating a new GPG key (a certify-only master key plus signing, encryption and authentication subkeys) and moving the subkeys onto a YubiKey.

Most steps are interactive, so run them by hand rather than as a script. For a longer explanation of each step, and of the other YubiKey features (FIDO2, PIV, SSH), see [The Paranoid Lunatic's Guide to Yubikey](https://github.com/work-org/new-docs/blob/master/The%20Paranoid%20Lunatic's%20Guide%20to%20Yubikey.md).

Based on [DataDog/yubikey](https://github.com/DataDog/yubikey) and [drduh/YubiKey-Guide](https://github.com/drduh/YubiKey-Guide/tree/1ad37577db92726eadde4dc302a6f982ba7e82dc#create-temporary-working-directory-for-gpg).

## 1. Check the YubiKey

Make sure only the YubiKey you mean to set up is plugged in.

```bash
ykman info
gpg --card-status
```

## 2. Reset the OpenPGP applet

> [!WARNING]
> This deletes every OpenPGP key on the YubiKey and restores the default PINs. Skip it for a new key.

```bash
ykman openpgp reset
```

## 3. Turn off the applications that aren't used

```bash
ykman config usb --disable OATH
ykman config usb --disable HSMAUTH
ykman config usb --disable OTP
ykman config usb --disable PIV
```

Use `ykman config nfc --disable ...` for the same applications over NFC, if the key has it.

## 4. Create a temporary GnuPG home

Generate the keys in a throwaway directory so the master key never touches `~/.gnupg`.

```bash
export GNUPGHOME=$(mktemp -d); echo $GNUPGHOME
cat << EOF > $GNUPGHOME/gpg.conf
use-agent
personal-cipher-preferences AES256 AES192 AES
personal-digest-preferences SHA512 SHA384 SHA256
default-preference-list SHA512 SHA384 SHA256 SHA224 AES256 AES192 AES CAST5 ZLIB BZIP2 ZIP Uncompressed
cert-digest-algo SHA512
s2k-digest-algo SHA512
s2k-cipher-algo AES256
charset utf-8
fixed-list-mode
no-comments
no-emit-version
no-greeting
keyid-format long
list-options show-uid-validity
verify-options show-uid-validity
with-fingerprint
with-fingerprint
EOF
```

`with-fingerprint` is there twice on purpose: given twice, gpg also prints the subkey fingerprints.

## 5. Generate the master key

```bash
gpg --expert --full-generate-key
```

Answer the prompts:

- `8` - RSA (set your own capabilities)
- `s` - turn off signing
- `e` - turn off encryption
- `a` - turn off authentication (this leaves only Certify)
- `q` - finished
- `4096` - key size
- `10y` - expiry

Then save the key ID:

```bash
KEYID=$(gpg --list-secret-keys --with-colons | awk -F: '$1=="sec"{print $5; exit}'); echo $KEYID
```

## 6. Add the other identities

```bash
gpg --edit-key $KEYID
```

- `adduid` - for each extra email address
- `uid 1` then `primary` - pick the primary identity
- `trust` then `5` - ultimate trust
- `save`

## 7. Add the subkeys

```bash
gpg --expert --edit-key $KEYID
```

Run `addkey` three times, each time choosing `8` (RSA, set your own capabilities), `4096` and `10y`, and toggling the capabilities so that only one is on:

| Subkey         | Toggle              | Leaves   |
| -------------- | ------------------- | -------- |
| Signing        | `e`, then `q`       | Sign     |
| Encryption     | `s`, then `q`       | Encrypt  |
| Authentication | `s`, `e`, `a`, `q`  | Auth     |

Then `save`.

## 8. Export and back up

Write the exports into `$GNUPGHOME`, so one copy of the directory backs up everything.

```bash
cd $GNUPGHOME
gpg --output revocation-certificate.asc --gen-revoke $KEYID
gpg --armor --export $KEYID > public-key.asc
gpg --armor --export-secret-keys $KEYID > master-with-subkeys.asc
gpg --armor --export-secret-subkeys $KEYID > subkeys.asc
cd -
```

Copy the whole directory somewhere offline (an encrypted USB stick) **before** moving the subkeys to the card: once they're on the card they can't be read back.

```bash
cp -av $GNUPGHOME /Volumes/<backup>/
```

## 9. Set up the card

```bash
gpg --card-edit
```

- `admin`
- `passwd`
  - `1` - change the PIN (default `123456`)
  - `3` - change the Admin PIN (default `12345678`)
  - `q`
- `name`, `lang`, `login`, `salutation`, `url` - set the card holder details. `url` is where the public key can be downloaded from.
- `quit`

## 10. Move the subkeys to the card

```bash
gpg --edit-key $KEYID
```

Select one subkey at a time (`key N` toggles the `*` next to it), move it, then deselect it:

- `key 1`, `keytocard`, `1` (Signature key), `key 1`
- `key 2`, `keytocard`, `2` (Encryption key), `key 2`
- `key 3`, `keytocard`, `3` (Authentication key)
- `save`

`gpg --list-secret-keys` should now show `ssb>` for each subkey, meaning it's a stub pointing at the card.

## 11. Clean up and use the card

Only once the backup from step 8 has been checked:

```bash
rm -rf $GNUPGHOME
unset GNUPGHOME
gpgconf --kill all
```

Import the public key into the normal keyring, then read the card so gpg links the subkeys to it:

```bash
gpg --import < /Volumes/<backup>/<tmp dir>/public-key.asc
gpg --card-status
```

Or, on another machine, fetch the public key from the URL stored on the card:

```bash
gpg --card-status | grep "public key" | cut -d: -f2- | xargs curl | gpg --import
```

Then `gpg --edit-key $KEYID`, `trust`, `5`, `save`.

## 12. Touch policies

Require a touch on the YubiKey to use each key. Each asks for the Admin PIN.

```bash
ykman openpgp keys set-touch sig on
ykman openpgp keys set-touch aut cached
ykman openpgp keys set-touch enc on
```

`aut` is `cached` (touch is remembered for 15 seconds) because it's used for SSH, and things like Composer open many SSH connections in a row.

## Switching between YubiKeys

gpg remembers which card holds the subkeys. After plugging in a different YubiKey with the same keys, tell gpg to read the new one:

```bash
gpg-connect-agent "scd serialno" "learn --force" /bye
```

To lists the keys the agent knows about use the following:

```bash
gpg-connect-agent 'keyinfo --list' /bye
```
