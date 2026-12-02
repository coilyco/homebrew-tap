class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.755.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.755.0/aos-darwin-arm64"
    sha256 "31eab5b9f480b5962d096949926cfb535dbd43c02d02d873d2871308cf82ac46"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.755.0/aoscompose-darwin-arm64"
      sha256 "31eab5b9f480b5962d096949926cfb535dbd43c02d02d873d2871308cf82ac46"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.755.0/aosguard-darwin-arm64"
      sha256 "252c998e631a3375891684f7e10faff3e931a1ee941b2e420aee1d7540e867d0"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.755.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "7009c80dff03f2eabd5bcc2d2f62e05ba5cc9248259a6c3acd018ce8c41ae014"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.755.0/aos-linux-amd64"
      sha256 "a3d227e9591b287637b84aff7ca1a7c494afefc59aa97a27b924d7388d6440d6"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.755.0/aoscompose-linux-amd64"
        sha256 "a3d227e9591b287637b84aff7ca1a7c494afefc59aa97a27b924d7388d6440d6"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.755.0/aosguard-linux-amd64"
        sha256 "bccd4ca72650f58e5700f1683b2f634a874262b49e1f9061e0acb665a6ccdb53"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.755.0/treehouse-linux-amd64"
        sha256 "cf6e3deb808813671a2873aa6bbacb5cbe9d7e2fbfe1a0fcca545c944b324d0c"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.755.0/aos-linux-arm64"
      sha256 "c4464406e0d3d0d0abcc8433f52fe56827d01986c90309b8cd8ff39b7e2a8a01"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.755.0/aoscompose-linux-arm64"
        sha256 "c4464406e0d3d0d0abcc8433f52fe56827d01986c90309b8cd8ff39b7e2a8a01"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.755.0/aosguard-linux-arm64"
        sha256 "6202d4126a49264aa282f9f27a3871f240475e02ff9acca4e00bfcd0b4be374b"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.755.0/treehouse-linux-arm64"
        sha256 "a0b298fcae79b610e3c9383fdafd3b44077b938e63cc67f90ca598c1a816de95"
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
