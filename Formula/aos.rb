class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.740.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.740.0/aos-darwin-arm64"
    sha256 "c82ffce6abc7960ac545ee0063fdb36d60d93c416acd4215cb84c485baaf1460"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.740.0/aoscompose-darwin-arm64"
      sha256 "c82ffce6abc7960ac545ee0063fdb36d60d93c416acd4215cb84c485baaf1460"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.740.0/aosguard-darwin-arm64"
      sha256 "ff8ce472c61155d2936e2641139d42ea3005c5cd31bb600508a9407d9bcab352"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.740.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "524f3e32be253af7d18182f2bf7ee93744766d23ab337a9212b6018a812aa8e9"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.740.0/aos-linux-amd64"
      sha256 "7d734b0f4bdfcd678587bedb290828c2d7678959662c6f6b51cd738b92e2a775"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.740.0/aoscompose-linux-amd64"
        sha256 "7d734b0f4bdfcd678587bedb290828c2d7678959662c6f6b51cd738b92e2a775"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.740.0/aosguard-linux-amd64"
        sha256 "0a16c4ecdab8f7ab1a4a85486a8d81f22e1e0f7c344a5d88978a56d8fc0cbbd6"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.740.0/treehouse-linux-amd64"
        sha256 "fd5e190754d250e8fe7ea522c0a06af6adeea96140c4ccfbce7628f023827faa"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.740.0/aos-linux-arm64"
      sha256 "1df420d148e735b570de1668194d0e799aa5cd3a77bee49736133d8bc8b04189"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.740.0/aoscompose-linux-arm64"
        sha256 "1df420d148e735b570de1668194d0e799aa5cd3a77bee49736133d8bc8b04189"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.740.0/aosguard-linux-arm64"
        sha256 "56ab5b4ffdcb8f6964155884ea7237c20a79c5395bd4a789158413ba4241f39c"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.740.0/treehouse-linux-arm64"
        sha256 "a29979af782e060ac723155c9c71c64e04cc375b584d408e40193b19b3ca56ed"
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
