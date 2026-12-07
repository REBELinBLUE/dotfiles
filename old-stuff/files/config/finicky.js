// @ts-check

/**
 * @typedef {import('/Applications/Finicky.app/Contents/Resources/finicky.d.ts')} Globals
 * @typedef {import('/Applications/Finicky.app/Contents/Resources/finicky.d.ts').FinickyConfig} FinickyConfig
 */

/**
 * @type {FinickyConfig}
 */
export default {
  defaultBrowser: "Safari",
  options: {
    checkForUpdates: true,
    logRequests: false,
    hideIcon: true,
    keepRunning: true
  },
  // rewrite: [
  //   {
  //     match: () => true,
  //     url: ({url}) => {
  //         const removeKeysStartingWith = ["utm_", "uta_"]; // Remove all query parameters beginning with these strings
  //         const removeKeys = ["fbclid", "gclid"]; // Remove all query parameters matching these keys

  //         const search = url.search
  //             .split("&")
  //             .map((parameter) => parameter.split("="))
  //             .filter(([key]) => !removeKeysStartingWith.some((startingWith) => key.startsWith(startingWith)))
  //             .filter(([key]) => !removeKeys.some((removeKey) => key === removeKey));

  //         return {
  //             ...url,
  //             search: search.map((parameter) => parameter.join("=")).join("&"),
  //         };
  //     },
  //   },
  // ],
  handlers: [
    {
      match: (url, options) => {
        if (options.opener?.bundleId === "com.bluebanana-software.inyourface") {
            return url.host.includes("google.com")
        }

        return url.host.startsWith("meet.google.com")
      },
      browser: (url) => ({
        name: "Google Chrome",
        profile: "LendInvest",
        args: [
            "--app-id=kjgfgldnnfoeklkmfkjfagphfepbbdan",
            `--app-launch-url-for-shortcuts-menu-item=${url.toString()}`,
        ]
      })
    },
  ]
}
