class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.686.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.686.0/aos-darwin-arm64"
    sha256 "3186d3df95a1451ab0055c8edf2c8277258864d3ca94f6c6dfc19337eb0f247e"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.686.0/aoscompose-darwin-arm64"
      sha256 "3186d3df95a1451ab0055c8edf2c8277258864d3ca94f6c6dfc19337eb0f247e"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.686.0/aosguard-darwin-arm64"
      sha256 "3be2e3bc0550cd8385a5e0bc1ffdccecb79bb68eb474d815b2132cefc4cddd50"
    end
    resource "aterm" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.686.0/aterm-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "4ad316a70450aa5454fbbbc73057e9e943687b0d50c2ca65376fcd9bda8dc3e3"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.686.0/aos-linux-amd64"
      sha256 "7ce7d89c470de0b1df697a8d81759171bb2f69bfe87bf17a3f8d131fbb541c19"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.686.0/aoscompose-linux-amd64"
        sha256 "7ce7d89c470de0b1df697a8d81759171bb2f69bfe87bf17a3f8d131fbb541c19"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.686.0/aosguard-linux-amd64"
        sha256 "219ff829a6b232bd86529f58c1165efb7523832cfcaea8de93d9b65c53601462"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.686.0/aterm-linux-amd64"
        sha256 "da49283536dd8a7508f5b87d3ba811e850224ab7533891e5039ea9fa2d531e6b"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.686.0/aos-linux-arm64"
      sha256 "9d0cfef3e33e06cfadc77ade0f623a1276373fe341654b85a2a6405960ee0c90"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.686.0/aoscompose-linux-arm64"
        sha256 "9d0cfef3e33e06cfadc77ade0f623a1276373fe341654b85a2a6405960ee0c90"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.686.0/aosguard-linux-arm64"
        sha256 "71af0f5c8f1c423b177a2c53b1aa8807aa3e32615f59083760d6b0b89a4e6557"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.686.0/aterm-linux-arm64"
        sha256 "e8dadcb55fdff3944912b41a30f73f59682caa75628fd0fa5893c528a074dcb1"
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
