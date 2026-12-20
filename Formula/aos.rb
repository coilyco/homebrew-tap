class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1006.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1006.0/aos-darwin-arm64"
    sha256 "3e5e195fe2cfb0cb69deaba77400c0b20c085aef16e9cb0a7e9d7c9bc1ea48d6"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1006.0/aoscompose-darwin-arm64"
      sha256 "3e5e195fe2cfb0cb69deaba77400c0b20c085aef16e9cb0a7e9d7c9bc1ea48d6"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1006.0/aosguard-darwin-arm64"
      sha256 "fedd8512385efbffa765192f49f1451a3734c8f3092f9546dcdcfa9b082e6953"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1006.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "14ecd323264c45c122a590b679607c25427472b4f67109235f1e1cd4a9056208"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1006.0/aos-linux-amd64"
      sha256 "a1b075207da4dfbe642d5e96e42d9075fc291fe65fb6a174df81ba0e9e110bbe"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1006.0/aoscompose-linux-amd64"
        sha256 "a1b075207da4dfbe642d5e96e42d9075fc291fe65fb6a174df81ba0e9e110bbe"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1006.0/aosguard-linux-amd64"
        sha256 "7de4ddf6759eb9675145975c249c5420995b5c99ebfdf0071eb683aeab4ebf17"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1006.0/treehouse-linux-amd64"
        sha256 "5790d0cf2a5aec7beb14ad5745ba4647533e72776eee39b7e7b1ea64c0881e58"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1006.0/aos-linux-arm64"
      sha256 "971a203c7ef4b304ea9dc6f7650da5cff8d1a8158afd87bd84059e3aa154a315"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1006.0/aoscompose-linux-arm64"
        sha256 "971a203c7ef4b304ea9dc6f7650da5cff8d1a8158afd87bd84059e3aa154a315"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1006.0/aosguard-linux-arm64"
        sha256 "c85ba40b7223765d864f0ef0950cf9220c1915cc44f297ff603301c7eede4195"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1006.0/treehouse-linux-arm64"
        sha256 "e5806795f1f1c5beaa0a6dba16fb3bc8449d08b874435ae66322eec0e3c6639b"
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
