class SetappCli < Formula
  desc "Install and manage Setapp apps from the terminal"
  homepage "https://github.com/maximlevey/setapp-cli"
  url "https://github.com/maximlevey/setapp-cli/releases/download/v2.3.0/setapp-cli-v2.3.0-macos-universal.tar.gz"
  sha256 "0e3dbfa1cbba50cf5bc8904e6d8a3f1eff153c548fa9240b6a0b11966eeb5cfd"
  license "MIT"

  livecheck do
    url :stable
    strategy :github_latest
  end

  depends_on macos: :monterey

  # On Setapp 3.53.0 and later, setapp-cli runs the agent from Setapp 3.52.3 while it
  # installs and removes apps, unpacking it from this archive to the temporary folder.
  # Kept packed: Homebrew rewrites and re-signs executables it installs, which would
  # break Setapp's signature. Keeping it here means `brew uninstall` removes it.
  resource "setapp-agent" do
    url "https://dl.devmate.com/com.setapp.DesktopClient/146/1778598233/Setapp-146.zip",
        using: :nounzip
    mirror "https://s3-us-west-2.amazonaws.com/dl.devmate.com/com.setapp.DesktopClient/146/1778598233/Setapp-146.zip"
    mirror "https://web.archive.org/web/20261216223833id_/https://dl.devmate.com/com.setapp.DesktopClient/146/1778598233/Setapp-146.zip"
    sha256 "1f1cf36d9f8cfca27a3f6f59b2932ad02f690f5f53216fca68080ce22dab557e"
  end

  def install
    bin.install "setapp-cli"
    resource("setapp-agent").stage do
      libexec.install Dir["*.zip"].first => "Setapp-146.zip"
    end
  end

  def caveats
    "setapp-cli needs Setapp installed and signed in."
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/setapp-cli --version")
    system "ditto", "-x", "-k", libexec/"Setapp-146.zip", testpath
    agent = testpath/"Setapp.app/Contents/Library/LaunchServices/Setapp.app"
    system "codesign", "--verify", "--deep", "--strict", agent
    assert_match "TeamIdentifier=MEHY5QF425", shell_output("codesign --display --verbose=2 #{agent} 2>&1")
  end
end
