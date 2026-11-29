class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.709.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.709.0/aos-darwin-arm64"
    sha256 "cd8e287d5028c15ecbaf1e1afadb54f47792c6aad4ef0b237ec83f73cb1fc0e2"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.709.0/aoscompose-darwin-arm64"
      sha256 "cd8e287d5028c15ecbaf1e1afadb54f47792c6aad4ef0b237ec83f73cb1fc0e2"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.709.0/aosguard-darwin-arm64"
      sha256 "06dad1c2cb5343263ccfc4657434677bc91f0b384c4d1b08b0dfbd850c2cc46d"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.709.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "ad76f59b4726b4fdd1dd9fd8815735fe90ece8c10f9e12ac0b870eabc56dc11a"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.709.0/aos-linux-amd64"
      sha256 "803715b80d3fd9b676041cd1c08d0fb0ac79f63b0c456a1ef6cbfdb8a4aaa434"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.709.0/aoscompose-linux-amd64"
        sha256 "803715b80d3fd9b676041cd1c08d0fb0ac79f63b0c456a1ef6cbfdb8a4aaa434"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.709.0/aosguard-linux-amd64"
        sha256 "92eb4f9208c282505b078643436bd6fc40c8b217adfee7db747e9c1805102fe1"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.709.0/treehouse-linux-amd64"
        sha256 "a4b2812ef83be8f3120029a536d8af113e65fdda93bf5e0f3c8944093114a3a1"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.709.0/aos-linux-arm64"
      sha256 "8d32b772c9689242724aba0a94b77952b73cb9cbec7af8b72370ba05a36f8696"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.709.0/aoscompose-linux-arm64"
        sha256 "8d32b772c9689242724aba0a94b77952b73cb9cbec7af8b72370ba05a36f8696"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.709.0/aosguard-linux-arm64"
        sha256 "8ebb2bfb4dfba58fa4193067acdb39abf692c791b2aac2f009067c8ba4f88bc6"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.709.0/treehouse-linux-arm64"
        sha256 "35955c44e83ef2df6258c75d4c80b23114f27b97a45bb8c146143051c6594e2e"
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
