class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.806.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.806.0/aos-darwin-arm64"
    sha256 "12c44da4cdfcdbb92b9aa66e657de4792be071a08539bf8edd5756aca0c9abf3"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.806.0/aoscompose-darwin-arm64"
      sha256 "12c44da4cdfcdbb92b9aa66e657de4792be071a08539bf8edd5756aca0c9abf3"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.806.0/aosguard-darwin-arm64"
      sha256 "cc28de942d5728fc46f4d4cfab6255606a188d27fb0cbb991c220a757463e6ec"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.806.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "76061879c1a9857b7587f1dbba9c6e4d806bf272c1bd52e04b452d41943f6c7b"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.806.0/aos-linux-amd64"
      sha256 "7764c1deed1706eac3119823d97fe3203d084ce45154e6c201c3b44620d68085"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.806.0/aoscompose-linux-amd64"
        sha256 "7764c1deed1706eac3119823d97fe3203d084ce45154e6c201c3b44620d68085"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.806.0/aosguard-linux-amd64"
        sha256 "72df988008d8b5f60f5e8f08919126128ee2db536e76d7d68abf07f2f3da5b88"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.806.0/treehouse-linux-amd64"
        sha256 "25ff9229056d9bf79584f48582ec7924ee9ee4c96aad8484033e9bc726eedb76"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.806.0/aos-linux-arm64"
      sha256 "fa2e13e57d2970ff7af8eb0c0d3246d71281858ca422d0100cd8a722d2f1f010"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.806.0/aoscompose-linux-arm64"
        sha256 "fa2e13e57d2970ff7af8eb0c0d3246d71281858ca422d0100cd8a722d2f1f010"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.806.0/aosguard-linux-arm64"
        sha256 "343bbf80e1c7a04df24eed6d40ba03214dd3d3595a2cc7bfa83c5516f9f31420"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.806.0/treehouse-linux-arm64"
        sha256 "324e8a47c01aa64669980cc79e90a0b251ad58010bf04bdb168ea0094c26fe1f"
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
