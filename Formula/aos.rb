class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.898.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.898.0/aos-darwin-arm64"
    sha256 "1ad2715190b7c1d3a4bba41215bcad98b937a4ad66ab7c5bb3306f4d9576e1b3"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.898.0/aoscompose-darwin-arm64"
      sha256 "1ad2715190b7c1d3a4bba41215bcad98b937a4ad66ab7c5bb3306f4d9576e1b3"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.898.0/aosguard-darwin-arm64"
      sha256 "f5ec9b95786e6fe5c57780598027b46edc8ac1640f2954efdf530d2b3135032b"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.898.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "e44fcf85ca660504638d806b34e6def406b1596e2486f22cd596d8b24b8e7505"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.898.0/aos-linux-amd64"
      sha256 "958fbf37d3c85ffa90d9ccbeec42b4415e6ac0456565acacc77efc8e5c147f26"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.898.0/aoscompose-linux-amd64"
        sha256 "958fbf37d3c85ffa90d9ccbeec42b4415e6ac0456565acacc77efc8e5c147f26"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.898.0/aosguard-linux-amd64"
        sha256 "73cab33f6a1becce7b59f24651e48b5925dabbcbf1f7cefe69a05363670fbf8a"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.898.0/treehouse-linux-amd64"
        sha256 "bc4f6c5c5ad84ebea114f97db477e3b67d80b66b6b0d00e4fe53ec2c133691ba"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.898.0/aos-linux-arm64"
      sha256 "95ee51b955f100d5922286caea9349e9aae85e1e31c8c4f8b082666e392bec1e"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.898.0/aoscompose-linux-arm64"
        sha256 "95ee51b955f100d5922286caea9349e9aae85e1e31c8c4f8b082666e392bec1e"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.898.0/aosguard-linux-arm64"
        sha256 "96bd1ad9c6428ebc1675b5bac7a7f014cb522a1112ff5c49dce747aeb285e5a4"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.898.0/treehouse-linux-arm64"
        sha256 "e86e5326d3cad71523a5e2dfc757418eb0e199fd1f4ba4a128206c748d70d9ee"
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
