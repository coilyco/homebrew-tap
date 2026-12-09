class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.817.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.817.0/aos-darwin-arm64"
    sha256 "34b5d94b7804a845a4d440dacb4b9263d3b8c6207929573bebd793a4bd08992b"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.817.0/aoscompose-darwin-arm64"
      sha256 "34b5d94b7804a845a4d440dacb4b9263d3b8c6207929573bebd793a4bd08992b"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.817.0/aosguard-darwin-arm64"
      sha256 "abddd7727b2f1be1662272e0e7b11cfb22b8398a2dde913b36553c021640a092"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.817.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "9961ec3dccd0f9e0ca4c5fa40cbb309bc0d690ff4047cf6872e5c5ff58435942"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.817.0/aos-linux-amd64"
      sha256 "3e405d6e42d2ed9448a7a1d44080a846af7ae41353da4b52617c8bc23eddbbb3"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.817.0/aoscompose-linux-amd64"
        sha256 "3e405d6e42d2ed9448a7a1d44080a846af7ae41353da4b52617c8bc23eddbbb3"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.817.0/aosguard-linux-amd64"
        sha256 "d73e676ac165c6976ae5ec1f8be99aea03c991620769b6bc253dadfb32744433"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.817.0/treehouse-linux-amd64"
        sha256 "26ebee5bc095dfd721278ab97228613e26627cfafc50c0d1c924bcbe040428a6"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.817.0/aos-linux-arm64"
      sha256 "d33e6554f76606701c6fd8de74f7f241b53df53e5fbe1aeda7dd1d68d7ba1b12"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.817.0/aoscompose-linux-arm64"
        sha256 "d33e6554f76606701c6fd8de74f7f241b53df53e5fbe1aeda7dd1d68d7ba1b12"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.817.0/aosguard-linux-arm64"
        sha256 "2a87d4e7830e55cca8b411412fb7236779166f673b2276d75fbb4acf4a43eaab"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.817.0/treehouse-linux-arm64"
        sha256 "04541f8bbacff1c1761fbac393481e594ff7db777e131bb5f1804216984f3edd"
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
