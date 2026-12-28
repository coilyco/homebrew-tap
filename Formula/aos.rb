class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1140.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1140.0/aos-darwin-arm64"
    sha256 "995e6ed42c84bb9c46d2aae1399cf05db15511753279e9c73b79657c462851fc"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1140.0/aoscompose-darwin-arm64"
      sha256 "995e6ed42c84bb9c46d2aae1399cf05db15511753279e9c73b79657c462851fc"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1140.0/aosguard-darwin-arm64"
      sha256 "561eedd18a39e1bb1f6607f79f732acc182d9cbe52307aa101d8677e435c9faa"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1140.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "9f8fd1bd3f8c14991e137b2761c5e6725425c0c1f0c8a15e040c4d75b0a5f0bb"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1140.0/aos-linux-amd64"
      sha256 "c4faec849326bd880c5c2aed2673ace934d821809a261bb2564bd2b797603946"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1140.0/aoscompose-linux-amd64"
        sha256 "c4faec849326bd880c5c2aed2673ace934d821809a261bb2564bd2b797603946"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1140.0/aosguard-linux-amd64"
        sha256 "1eed03bfac9e5ae9e7056620ab06e7fe9b732a2536434069d02715c33a71d143"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1140.0/treehouse-linux-amd64"
        sha256 "e28e65ebb563722c214d634d84f94fbe6cebee7690b0a47dacf5fc1bf32eebfa"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1140.0/aos-linux-arm64"
      sha256 "3bbceb0d9ffcb451884022aabc295ade1f5a445737829dcd670923d51c3f2331"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1140.0/aoscompose-linux-arm64"
        sha256 "3bbceb0d9ffcb451884022aabc295ade1f5a445737829dcd670923d51c3f2331"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1140.0/aosguard-linux-arm64"
        sha256 "857b9a54b3ab34d5327a9b28b26a068c7206e9301cb384945f1df93ce705de60"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1140.0/treehouse-linux-arm64"
        sha256 "d1853cd1a3d2354a8f336e6f77b239a213c57d39fc2a068632b637951d06ce7d"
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
