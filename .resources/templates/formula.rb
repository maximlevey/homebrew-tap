# Template for a new formula: `just new <name>` copies it to
# Formula/<name>.rb with NAME and Name filled in. Replace the rest, then
# `just audit <name>`. Delete this comment block in the copy.
class Name < Formula
  desc "One line on what NAME does"
  homepage "https://github.com/maximlevey/NAME"
  url "https://github.com/maximlevey/NAME/releases/download/v0.1.0/NAME-0.1.0-macos-arm64.tar.gz"
  sha256 "0000000000000000000000000000000000000000000000000000000000000000"

  livecheck do
    url :stable
    strategy :github_latest
  end

  depends_on arch: :arm64
  depends_on :macos

  def install
    bin.install "NAME"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/NAME --version")
  end
end
