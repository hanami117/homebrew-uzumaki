cask "uzumaki" do
  version "0.6.1"
  sha256 arm:   "94686e3eab1cf964ce24752ce6d8250ec547006bd6e66d9632d843008c79c13d",
         intel: "84b336a1ab949115410f4a4442d0050f08bc4a2c70bb28ec46d08d5fa4da988c"

  # One DMG per architecture (Intel Macs since 0.4.8): Uzumaki-<release>.dmg on Apple silicon,
  # Uzumaki-<release>-x86_64.dmg on Intel.
  arch arm: "", intel: "-x86_64"
  # Build 1: tag v0.1.0, Uzumaki-0.1.0.dmg. Build 2 and up: tag v0.1.0-2, Uzumaki-0.1.0-2.dmg.
  url "https://github.com/hanami117/uzumaki/releases/download/v#{version.csv.second ? "#{version.csv.first}-#{version.csv.second}" : version}/Uzumaki-#{version.csv.second ? "#{version.csv.first}-#{version.csv.second}" : version}#{arch}.dmg"
  name "Uzumaki"
  desc "Native desktop client for Apple Music"
  homepage "https://getuzumaki.app/"

  # Tags are v<version> or v<version>-<build>; the build becomes Homebrew's ",<build>".
  livecheck do
    url :url
    regex(/^v?(\d+(?:\.\d+)+)(?:-(\d+))?$/i)
    strategy :github_latest do |json, regex|
      match = json["tag_name"]&.match(regex)
      next if match.blank?

      match[2] ? "#{match[1]},#{match[2]}" : match[1]
    end
  end

  # The app's own update notice only points here; it never replaces itself.
  auto_updates false
  depends_on macos: :ventura

  app "Uzumaki.app"
  binary "#{appdir}/Uzumaki.app/Contents/MacOS/uzu"

  uninstall quit: "io.github.hanami117.uzumaki"

  # Settings and hooks live in ~/.config/uzumaki on macOS too; caches in ~/.cache/uzumaki; state
  # (update check, uzu) in ~/.local/state/uzumaki; playlist pictures in ~/.local/share/uzumaki; the
  # Apple Music sign-in (Electron's profile) in ~/Library/Application Support/uzumaki/bridge; the
  # log in ~/Library/Logs/Uzumaki. Not removable here: the login's Keychain item (Electron's
  # "Safe Storage"), which Keychain Access can delete.
  zap trash: [
    "~/.cache/uzumaki",
    "~/.config/uzumaki",
    "~/.local/share/uzumaki",
    "~/.local/state/uzumaki",
    "~/Library/Application Support/uzumaki",
    "~/Library/Logs/Uzumaki",
    "~/Library/Preferences/io.github.hanami117.uzumaki.plist",
    "~/Library/Saved Application State/io.github.hanami117.uzumaki.savedState",
  ]

  caveats <<~EOS
    Uzumaki is not notarized. On first launch macOS refuses it: open
      System Settings → Privacy & Security
    and click "Open Anyway". Or run:
      xattr -dr com.apple.quarantine #{appdir}/Uzumaki.app
    An Apple Music subscription is needed for playback.
  EOS
end
