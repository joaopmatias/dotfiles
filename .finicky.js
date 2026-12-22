// ~/.finicky.js -> ~/projects/dotfiles/.finicky.js
// Google (google.com and subdomains) opens in Helium; everything else in Firefox.
export default {
  defaultBrowser: "Firefox",
  handlers: [
    {
      match: ["google.com/*", "*.google.com/*"],
      browser: "Helium",
    },
  ],
};
