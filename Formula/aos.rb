class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.675.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.675.0/aos-darwin-arm64"
    sha256 "e92e0682a3972f275d9e4a3e5000d6ba2cd44a0018573ec6cef84b69b46a594f"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.675.0/aoscompose-darwin-arm64"
      sha256 "e92e0682a3972f275d9e4a3e5000d6ba2cd44a0018573ec6cef84b69b46a594f"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.675.0/aosguard-darwin-arm64"
      sha256 "487c881f9655fdbf73c100715f2987154fed949a1bad4a60278f39ec698840db"
    end
    resource "aterm" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.675.0/aterm-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "70fc3eb0ba2e1e797b81d5d6263c2390503311901919a7a09a7211ab01d22a76"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.675.0/aos-linux-amd64"
      sha256 "50dadcc94f3e55f787de544e4a0a99de66e48db08c4c6eda1334426aa0888ed5"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.675.0/aoscompose-linux-amd64"
        sha256 "50dadcc94f3e55f787de544e4a0a99de66e48db08c4c6eda1334426aa0888ed5"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.675.0/aosguard-linux-amd64"
        sha256 "4c6e998ddea6af965221e220ae6b0c5f0a82b0fbde696c52d7c88b8cd882d8cc"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.675.0/aterm-linux-amd64"
        sha256 "fc82d4ae3cd08e41e7522353c401c8e7d45bbc9d459a20ca7dd3b8f00bd83128"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.675.0/aos-linux-arm64"
      sha256 "62c01403dd0cc2e21c1f07b84187cf6e37f5d8095349d705d9ff72b3e2157d0e"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.675.0/aoscompose-linux-arm64"
        sha256 "62c01403dd0cc2e21c1f07b84187cf6e37f5d8095349d705d9ff72b3e2157d0e"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.675.0/aosguard-linux-arm64"
        sha256 "bf4c46cc2921029395f7ef3a07a536fb98c40d882974ed10c1c07276e0df8441"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.675.0/aterm-linux-arm64"
        sha256 "47d41ec0d8e7249974e2233df71efc73aefb35ff143f0cac3a4415e7ec4587e3"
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
