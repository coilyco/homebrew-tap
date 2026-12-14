class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.855.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.855.0/aos-darwin-arm64"
    sha256 "9b566b09297c731c5a9c0404f51a807d99e18898a3d5135854cdfa35bef94eef"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.855.0/aoscompose-darwin-arm64"
      sha256 "9b566b09297c731c5a9c0404f51a807d99e18898a3d5135854cdfa35bef94eef"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.855.0/aosguard-darwin-arm64"
      sha256 "2ec9c7d4cbc22d71b4ae7839cb5d3751d696212262566df32f3039a235159b81"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.855.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "71c53eb401c6e21c990eee9caf301f3e5a6b8943be3ebe132c3489ad7e972c15"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.855.0/aos-linux-amd64"
      sha256 "17be5776a9ab1639d855e4caec6e9e5a6a1acd8851a10362fe3375db24bcc25b"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.855.0/aoscompose-linux-amd64"
        sha256 "17be5776a9ab1639d855e4caec6e9e5a6a1acd8851a10362fe3375db24bcc25b"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.855.0/aosguard-linux-amd64"
        sha256 "1b95d09c6fc116090482f13066bcb05279910db9e907adf9d66883facb3a8c36"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.855.0/treehouse-linux-amd64"
        sha256 "4a89f088a333bda9e8cac52d2981b87fa91fc40c0c4fdf8adac6ce14d351e675"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.855.0/aos-linux-arm64"
      sha256 "e50e9101c298d83d6913e75e3d9ca7a31cfafcddb4d843adf40e8399dfff2bd5"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.855.0/aoscompose-linux-arm64"
        sha256 "e50e9101c298d83d6913e75e3d9ca7a31cfafcddb4d843adf40e8399dfff2bd5"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.855.0/aosguard-linux-arm64"
        sha256 "f4de68a30f7dccbcf2a3fae9c06234e49d8d1653062e4dc845138f5e52483699"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.855.0/treehouse-linux-arm64"
        sha256 "b63d4dd116cd47c7ed981b5387a7ed92180d12ff8543282458ca8712df668648"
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
