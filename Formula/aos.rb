class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1011.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1011.0/aos-darwin-arm64"
    sha256 "a3d7c702c2db0faf7c9d149b4589a5f7806ba9dbb84c17487dc6cf66bfcec272"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1011.0/aoscompose-darwin-arm64"
      sha256 "a3d7c702c2db0faf7c9d149b4589a5f7806ba9dbb84c17487dc6cf66bfcec272"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1011.0/aosguard-darwin-arm64"
      sha256 "e13a24790da1a2c09c62f0cd4443fbed07a9159e7e7ab38f45f80eabe98ab52c"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1011.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "5882f0a659c7ac8a8fbf62cf2bd344e4a64aea7be41e49cee1cf3e9a2aded0d7"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1011.0/aos-linux-amd64"
      sha256 "04d0f484e60a03dc4feb242d9b25a051c57317edb69328a4886d9ecec7e5cb04"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1011.0/aoscompose-linux-amd64"
        sha256 "04d0f484e60a03dc4feb242d9b25a051c57317edb69328a4886d9ecec7e5cb04"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1011.0/aosguard-linux-amd64"
        sha256 "2e18883658e5f5b76efeebf2f462c6d10ddcd59c5bd0b83938c030f58e63889d"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1011.0/treehouse-linux-amd64"
        sha256 "5a0e68f0940d00340156cc89d1129de9830f5c73668585513d26a7e1de9acdf3"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1011.0/aos-linux-arm64"
      sha256 "ca38aec0e79219d3be66a1a1e7ff020a306276bc934a3f4dd9531ccefdd1dfe1"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1011.0/aoscompose-linux-arm64"
        sha256 "ca38aec0e79219d3be66a1a1e7ff020a306276bc934a3f4dd9531ccefdd1dfe1"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1011.0/aosguard-linux-arm64"
        sha256 "56c8a5145690d79833a3239dbd6d544f67af4e4def1e0598893fe7f2a1e17ece"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1011.0/treehouse-linux-arm64"
        sha256 "506a6b69cb8412848f3e71dac567484c67df436950783d43f0791d80230250d0"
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
