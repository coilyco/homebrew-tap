class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.679.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.679.0/aos-darwin-arm64"
    sha256 "a1179be884f7829efcfd356e55ccbe1403b7dce845b4f92102c0829ccf179a77"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.679.0/aoscompose-darwin-arm64"
      sha256 "a1179be884f7829efcfd356e55ccbe1403b7dce845b4f92102c0829ccf179a77"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.679.0/aosguard-darwin-arm64"
      sha256 "39d98269b9e8f220d39fd64784f3046bc1a6b48b3370798bbf28ec67763300c7"
    end
    resource "aterm" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.679.0/aterm-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "e66b78b2982ad753cf9a3e561f12bf72dd7ffe333c6bf92f4c6bba99e7d85c8e"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.679.0/aos-linux-amd64"
      sha256 "d7e20cf9fc7bed1c1dc521d9b5535cb1dd3378d45ed7969ea97584a1c4b55aa3"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.679.0/aoscompose-linux-amd64"
        sha256 "d7e20cf9fc7bed1c1dc521d9b5535cb1dd3378d45ed7969ea97584a1c4b55aa3"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.679.0/aosguard-linux-amd64"
        sha256 "9f43eb094babf176140b5cfb28c4ea87cb1a9641b456d84428f661516fa5f63f"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.679.0/aterm-linux-amd64"
        sha256 "ce06af08fdb7edf1f1845a838cf1993e7d3a18ee51d8fbd0ff28c28e4892e92f"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.679.0/aos-linux-arm64"
      sha256 "9d7fc7b7219bcaa0c2e978bfc63dc07ede165b71b600a18dd1d881cf208f2895"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.679.0/aoscompose-linux-arm64"
        sha256 "9d7fc7b7219bcaa0c2e978bfc63dc07ede165b71b600a18dd1d881cf208f2895"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.679.0/aosguard-linux-arm64"
        sha256 "5dc569179570cd87a628fa6552e83558c7e9145b10f4724a015828d5d2e9385a"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.679.0/aterm-linux-arm64"
        sha256 "49a9ffe663cfe9337cdc8ba87f0f3e480ae25163a84b0c9520d32aee2e7b701d"
      end
    end
  end

  def install
    bin.install Dir["aos-*"].first => "aos"
    resource("aoscompose").stage { bin.install Dir["aoscompose-*"].first => "aoscompose" }
    bin.install_symlink bin/"aoscompose" => "aoscomposed"
    resource("aosguard").stage { bin.install Dir["aosguard-*"].first => "aosguard" }
    # macOS installs the signed bundle, whole (:nounzip) because a stage would
    # step into it, and links bin/aterm to its executable. See docs/aos-cli.md.
    if OS.mac?
      resource("aterm").stage do
        system "tar", "-xzf", Dir["*.tar.gz"].first, "-C", prefix
      end
      bin.install_symlink prefix/"Treehouse.app/Contents/MacOS/aterm"
    else
      resource("aterm").stage { bin.install Dir["aterm-*"].first => "aterm" }
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/aos version")
    assert_match version.to_s, shell_output("#{bin}/aoscompose version")
    assert_match version.to_s, shell_output("#{bin}/aoscomposed version")
    assert_match version.to_s, shell_output("#{bin}/aosguard --version")
    assert_match version.to_s, shell_output("#{bin}/aterm --version")
  end
end
