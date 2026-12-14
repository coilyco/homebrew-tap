class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.920.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.920.0/aos-darwin-arm64"
    sha256 "7909c570675f18582ba6d6c3c7557e874db85f72501b8c3017f729a42515a923"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.920.0/aoscompose-darwin-arm64"
      sha256 "7909c570675f18582ba6d6c3c7557e874db85f72501b8c3017f729a42515a923"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.920.0/aosguard-darwin-arm64"
      sha256 "3db6313aeda07bbe3da98efc70d568144b514a821d0e06fa5c2cacd0bc4135ad"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.920.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "f3d814c795729e517f31d7ca1a3b2a7813c3e961d93bc60c9b6ccfcaf62a222d"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.920.0/aos-linux-amd64"
      sha256 "64c115f3095339383dadb0b124c84b1063af3b3423ce1c9cc422e35c1917863d"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.920.0/aoscompose-linux-amd64"
        sha256 "64c115f3095339383dadb0b124c84b1063af3b3423ce1c9cc422e35c1917863d"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.920.0/aosguard-linux-amd64"
        sha256 "0258262c58de57ef0fcd1bea4f53e81e162d79f9805fae25801cc90d20f857cc"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.920.0/treehouse-linux-amd64"
        sha256 "d12fc3d687002f827211535eefce13d055aec7c40637a626f31439a105f1813b"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.920.0/aos-linux-arm64"
      sha256 "4255f611bb967fd1d4e4c5c27f19a8cbb47b90d3c6e358b4276adaf7d9716aee"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.920.0/aoscompose-linux-arm64"
        sha256 "4255f611bb967fd1d4e4c5c27f19a8cbb47b90d3c6e358b4276adaf7d9716aee"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.920.0/aosguard-linux-arm64"
        sha256 "098adaf9981f278709a9fa6607b2d2638e29694e78f48ef3e046395af017657e"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.920.0/treehouse-linux-arm64"
        sha256 "5ead4b4b19de2ec40f4c89971a397c72b8fb5bcdcf71f74e0dd75b02eb073a60"
      end
    end
  end

  def install
    bin.install Dir["aos-*"].first => "aos"
    resource("aoscompose").stage { bin.install Dir["aoscompose-*"].first => "aoscompose" }
    bin.install_symlink bin/"aoscompose" => "aoscomposed"
    resource("aosguard").stage { bin.install Dir["aosguard-*"].first => "aosguard" }
    # macOS installs the signed bundle, whole (:nounzip) because a stage would
    # step into it, and links bin/treehouse to its executable. See docs/aos-cli.md.
    if OS.mac?
      resource("treehouse").stage do
        system "tar", "-xzf", Dir["*.tar.gz"].first, "-C", prefix
      end
      bin.install_symlink prefix/"Treehouse.app/Contents/MacOS/treehouse"
    else
      resource("treehouse").stage { bin.install Dir["treehouse-*"].first => "treehouse" }
    end
    # aterm is the old name, kept for one release window (COI-3950).
    bin.install_symlink bin/"treehouse" => "aterm"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/aos version")
    assert_match version.to_s, shell_output("#{bin}/aoscompose version")
    assert_match version.to_s, shell_output("#{bin}/aoscomposed version")
    assert_match version.to_s, shell_output("#{bin}/aosguard --version")
    assert_match version.to_s, shell_output("#{bin}/treehouse --version")
    assert_match version.to_s, shell_output("#{bin}/aterm --version")
  end
end
