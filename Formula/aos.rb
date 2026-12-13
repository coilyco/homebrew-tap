class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.830.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.830.0/aos-darwin-arm64"
    sha256 "75b027cd5b139956c9fd0b24baee275371748655bab676be17d4cd9c586a7a16"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.830.0/aoscompose-darwin-arm64"
      sha256 "75b027cd5b139956c9fd0b24baee275371748655bab676be17d4cd9c586a7a16"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.830.0/aosguard-darwin-arm64"
      sha256 "398ac34c7972391221e46ec84ceaf54fe52ab9674e60765b3faa618424844fca"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.830.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "61a45b0255b5b1fb87672ea9040d79b8fb83a2aff890c70db3665ccfcb359c5b"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.830.0/aos-linux-amd64"
      sha256 "5b262ace38b9750761ffd19acbc5f397bb299946002e1ad9d981f9509a26ad50"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.830.0/aoscompose-linux-amd64"
        sha256 "5b262ace38b9750761ffd19acbc5f397bb299946002e1ad9d981f9509a26ad50"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.830.0/aosguard-linux-amd64"
        sha256 "a648f40874820b36594045301cd08f9aa6561ca9191ad9748c9eef1bbef47f49"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.830.0/treehouse-linux-amd64"
        sha256 "59e56b94de836672b4b5a8034d7523b323a3a534d15cc012e5d20eace523681e"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.830.0/aos-linux-arm64"
      sha256 "7b327ad3e1c0b9c6807dc3dad4aba2c2032aa5b6b9e40fe65f188219155950f9"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.830.0/aoscompose-linux-arm64"
        sha256 "7b327ad3e1c0b9c6807dc3dad4aba2c2032aa5b6b9e40fe65f188219155950f9"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.830.0/aosguard-linux-arm64"
        sha256 "ac9b7394982041a08711e4c7ebf74b90a482675f1d2d66501c652fa50de52389"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.830.0/treehouse-linux-arm64"
        sha256 "d15c33db65fe6f658c3239d9cdb16ad062ec48f7793fb2e78ef56c34dfcc67be"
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
