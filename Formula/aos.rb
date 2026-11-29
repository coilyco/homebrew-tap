class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.689.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.689.0/aos-darwin-arm64"
    sha256 "60835b521727f87f00c84b5029eeeb03d95d78edb873f0b86294fe67416afa10"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.689.0/aoscompose-darwin-arm64"
      sha256 "60835b521727f87f00c84b5029eeeb03d95d78edb873f0b86294fe67416afa10"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.689.0/aosguard-darwin-arm64"
      sha256 "cb94065ce7098e58f65b1f588c0f711a602efd6315482a612d3f0c74d841c3bb"
    end
    resource "aterm" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.689.0/aterm-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "1e259bb7e2e3d2762cc9fc3b7c1cbedf07c6bd9d7cdb4b6fc9cd77ebb00d6ed4"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.689.0/aos-linux-amd64"
      sha256 "77193605d71f9318f8b31499e7bb5a46d1eeb12862ec01e1f8658aae923210bf"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.689.0/aoscompose-linux-amd64"
        sha256 "77193605d71f9318f8b31499e7bb5a46d1eeb12862ec01e1f8658aae923210bf"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.689.0/aosguard-linux-amd64"
        sha256 "cb706ad8fcaf59053c366ee1fbe9700d939b564e967c6fcd745d64575408526e"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.689.0/aterm-linux-amd64"
        sha256 "6e627dc37b88a6eaac83b181a488a0163d813d0a2d5d55df3db6e146e475d4de"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.689.0/aos-linux-arm64"
      sha256 "037ddcef21876e07a214e2bafb072882615f81ae2f5c97c2293e032308cd37bf"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.689.0/aoscompose-linux-arm64"
        sha256 "037ddcef21876e07a214e2bafb072882615f81ae2f5c97c2293e032308cd37bf"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.689.0/aosguard-linux-arm64"
        sha256 "9adf6462b2bc61967b0bcbf329277cecd17945153e222fac2a74012afa4e7f99"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.689.0/aterm-linux-arm64"
        sha256 "fc40cb5f30e9ffa3c70244a9749af07f5062269c45c1a785df1ab5692e92e37a"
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
