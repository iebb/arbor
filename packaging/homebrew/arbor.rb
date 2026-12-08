# Homebrew cask for Arbor (synced automatically to iebb/homebrew-tap on each release).
#   brew install --cask iebb/tap/arbor
cask "arbor" do
  version "0.6.0"
  sha256 "6aa55de3bf7e8e5d78b00e552a624f4e72399e593902a06f823cf9f6d05383dd"

  url "https://github.com/iebb/arbor/releases/download/v#{version}/Arbor-#{version}.zip"
  name "Arbor"
  desc "File manager modelled on Windows 11 File Explorer"
  homepage "https://arbor.ieb.app/"

  livecheck do
    url :url
    strategy :github_latest
  end

  auto_updates true
  depends_on macos: :sonoma

  app "Arbor.app"

  zap trash: [
    "~/Library/Application Support/Arbor",
    "~/Library/Caches/io.github.iebb.arbor",
    "~/Library/Containers/io.github.iebb.arbor",
    "~/Library/Preferences/io.github.iebb.arbor.plist",
  ]
end
