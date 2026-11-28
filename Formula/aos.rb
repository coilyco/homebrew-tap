class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.665.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.665.0/aos-darwin-arm64"
    sha256 "565414763e7baae9870368378d42baaa334ccdcb7bc9bef405cff6f5cbf6c9c5"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.665.0/aoscompose-darwin-arm64"
      sha256 "565414763e7baae9870368378d42baaa334ccdcb7bc9bef405cff6f5cbf6c9c5"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.665.0/aosguard-darwin-arm64"
      sha256 "da7ed298d52853dac4879213ca144cd85bd425e7e91b9cce6e085f3fc540c30a"
    end
    resource "aterm" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.665.0/aterm-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "25379524ba28f3bd95b40d268927c7d136c1935169a18df95484eb8022d72371"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.665.0/aos-linux-amd64"
      sha256 "3c28d7a21781dc557607e9efa2f1aad0908ac7e1f7b5437dc0c030369514f31b"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.665.0/aoscompose-linux-amd64"
        sha256 "3c28d7a21781dc557607e9efa2f1aad0908ac7e1f7b5437dc0c030369514f31b"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.665.0/aosguard-linux-amd64"
        sha256 "4991b5d961fb78a762eb87cb06c7f323406b224f0f5ed5df310b8136cb77f264"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.665.0/aterm-linux-amd64"
        sha256 "470b0b3babeeadad217966c1b4ca75c09dd2276216e948699c93ef3e9d19fd47"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.665.0/aos-linux-arm64"
      sha256 "9d4b9ed74da8d52336d3b0eef4c8967b1a87851021beb0e2dcbccc87a761ef0f"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.665.0/aoscompose-linux-arm64"
        sha256 "9d4b9ed74da8d52336d3b0eef4c8967b1a87851021beb0e2dcbccc87a761ef0f"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.665.0/aosguard-linux-arm64"
        sha256 "5d8f3b695d0e8c30d7328091edb91a298d8f38db47bd12933e2e1094521b7cf7"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.665.0/aterm-linux-arm64"
        sha256 "890cdab6b5403ef240e10be84a210a9834e6567d7631679ad0e0106377dd3689"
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
