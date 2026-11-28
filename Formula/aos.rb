class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.658.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.658.0/aos-darwin-arm64"
    sha256 "68c84c1f48abc072af6d9fc1386e26a33483d7bc0aae5db66bf3a1eed91a93d1"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.658.0/aoscompose-darwin-arm64"
      sha256 "68c84c1f48abc072af6d9fc1386e26a33483d7bc0aae5db66bf3a1eed91a93d1"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.658.0/aosguard-darwin-arm64"
      sha256 "4851d8258fe59653f35b563be5d46e06d027eaa4b6454c55f8f5f718f45d3179"
    end
    resource "aterm" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.658.0/aterm-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "365e6a6eee422f5e0205d7c66add3a742541aeb5c09d2ce39d8a3f7feaebe63f"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.658.0/aos-linux-amd64"
      sha256 "590227a0aa7b369ae5b3ad53018e4cc869e5367d21da3c751f49349b69168bd8"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.658.0/aoscompose-linux-amd64"
        sha256 "590227a0aa7b369ae5b3ad53018e4cc869e5367d21da3c751f49349b69168bd8"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.658.0/aosguard-linux-amd64"
        sha256 "3e093ff69bfffbddc980146741e50223654c47b65aa1152cc02bb1c84a33c6de"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.658.0/aterm-linux-amd64"
        sha256 "c7ffe880607698f0b5145804932f631fa15af22d61a6d714b6791833935b6e88"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.658.0/aos-linux-arm64"
      sha256 "a844eac787b4c0e0c28cdb368a280921f3e2109c784b6c14ae6272e9ba7e6df1"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.658.0/aoscompose-linux-arm64"
        sha256 "a844eac787b4c0e0c28cdb368a280921f3e2109c784b6c14ae6272e9ba7e6df1"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.658.0/aosguard-linux-arm64"
        sha256 "4bdaab19bab558c67b537cd1ac2cb0ad7aafa94d016e9012041009f9b1361a7a"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.658.0/aterm-linux-arm64"
        sha256 "64fa31c5876218d9fee2463d4e239933f2e5bc9953c1c7ba2395e487c81b277d"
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
