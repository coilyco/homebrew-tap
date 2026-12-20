class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.983.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.983.0/aos-darwin-arm64"
    sha256 "072e2aa81f2ea1e94ee61f2a5ec83a5f24765b82302b98dd75a25375a51db629"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.983.0/aoscompose-darwin-arm64"
      sha256 "072e2aa81f2ea1e94ee61f2a5ec83a5f24765b82302b98dd75a25375a51db629"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.983.0/aosguard-darwin-arm64"
      sha256 "fbeb79fc52a7759bbde55a8cb1148932774a305f1909341920ed9ba529a0f8f5"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.983.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "59caa2349e975ef14f1ccc7d30c327854e9186a1a2732b7956142cdddef01e9e"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.983.0/aos-linux-amd64"
      sha256 "fd503688b5ecde5db35f0cd7145b406418b4afc0c1467682a13984bebf805008"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.983.0/aoscompose-linux-amd64"
        sha256 "fd503688b5ecde5db35f0cd7145b406418b4afc0c1467682a13984bebf805008"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.983.0/aosguard-linux-amd64"
        sha256 "5c9b372f74b5850da0b1f314f8664a844e8f3475f842df58a06c3dbc10ef9996"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.983.0/treehouse-linux-amd64"
        sha256 "0ec0e9b1275f184814506612860d2b83b4d037f6e7811765cdfcaa3529426366"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.983.0/aos-linux-arm64"
      sha256 "ce439fd49e5bfd530ddb9076ad6ae8877d6927f56cbbec40bcfb9f8a9478204b"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.983.0/aoscompose-linux-arm64"
        sha256 "ce439fd49e5bfd530ddb9076ad6ae8877d6927f56cbbec40bcfb9f8a9478204b"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.983.0/aosguard-linux-arm64"
        sha256 "75ea6eaf8b1bab7a2a803571488376db1fc14d1aed643baf6ae86a145e89c64b"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.983.0/treehouse-linux-arm64"
        sha256 "53a6fc8eea59d3bc6ac0a3d5476b54cdadf941f4f132872bfe784c8846eb8187"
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
