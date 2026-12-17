class SetappCli < Formula
  desc "Install and manage Setapp apps from the terminal"
  homepage "https://github.com/maximlevey/setapp-cli"
  url "https://github.com/maximlevey/setapp-cli/releases/download/v2.2.0/setapp-cli-v2.2.0-macos-universal.tar.gz"
  sha256 "2b31b2f586ed68103ff870326e1b9a51066c8517c3193e53d7fb0a327a52763a"
  license "MIT"

  livecheck do
    url :stable
    strategy :github_latest
  end

  depends_on macos: :monterey

  def install
    bin.install "setapp-cli"
  end

  def caveats
    <<~EOS
      setapp-cli needs Setapp installed and signed in.

      On Setapp 3.53.0 and later, the first install or remove downloads the
      agent from Setapp 3.52.3 (about 110 MB) to
        ~/Library/Application Support/setapp-cli
      `brew uninstall` leaves that folder; delete it to remove the agent.
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/setapp-cli --version")
  end
end
