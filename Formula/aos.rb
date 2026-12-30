class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1184.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1184.0/aos-darwin-arm64"
    sha256 "a0b10aa71cb473bf812240c44ba4d9025e0a890075023f6d48905f5f9abbfee1"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1184.0/aoscompose-darwin-arm64"
      sha256 "a0b10aa71cb473bf812240c44ba4d9025e0a890075023f6d48905f5f9abbfee1"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1184.0/aosguard-darwin-arm64"
      sha256 "d4bd872eff5c9bb29d7a357ac60eabef912a0d73a2279f3289a3e28994d58797"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1184.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "0555c5da068b2ca83eee4ea826ad6a1eba7dd8e3bb0b72860102510322711c09"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1184.0/aos-linux-amd64"
      sha256 "34dea843bf00e1deca2a15cfb82751a9b6ac0d0707cec8a650c6b041714b43d9"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1184.0/aoscompose-linux-amd64"
        sha256 "34dea843bf00e1deca2a15cfb82751a9b6ac0d0707cec8a650c6b041714b43d9"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1184.0/aosguard-linux-amd64"
        sha256 "08919e2374d01bcf949250c247b51b4d60ac8acc0fad976554995a6ba6b45cc4"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1184.0/treehouse-linux-amd64"
        sha256 "5cd08693e91a4d3edc3538e69bf211e4691a5465ce31233d332f9c760b0cfff6"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1184.0/aos-linux-arm64"
      sha256 "bc31e7d9af976a845a41eb0cb28b9685bbe365c330c2d852a3659e0b0b90e954"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1184.0/aoscompose-linux-arm64"
        sha256 "bc31e7d9af976a845a41eb0cb28b9685bbe365c330c2d852a3659e0b0b90e954"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1184.0/aosguard-linux-arm64"
        sha256 "7ba802f47d2871bd8ced33f8f3c3d01f5371dea8a1e95203a37d316e3cd6ae4d"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1184.0/treehouse-linux-arm64"
        sha256 "384ddac41fa8c2655bc6df6a190c7e74e8d5d2e503f672a0ab51b60da7154433"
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
    # treectl is the command. treehouse and aterm are its aliases (COI-3338).
    bin.install_symlink bin/"treehouse" => "treectl"
    bin.install_symlink bin/"treehouse" => "aterm"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/aos version")
    assert_match version.to_s, shell_output("#{bin}/aoscompose version")
    assert_match version.to_s, shell_output("#{bin}/aoscomposed version")
    assert_match version.to_s, shell_output("#{bin}/aosguard --version")
    assert_match version.to_s, shell_output("#{bin}/treectl --version")
    assert_match version.to_s, shell_output("#{bin}/treehouse --version")
    assert_match version.to_s, shell_output("#{bin}/aterm --version")
  end
end
