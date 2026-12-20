class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.974.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.974.0/aos-darwin-arm64"
    sha256 "79d0c5d78c0fdfd88959e3a6ccb0b23255b30d7db039d8de7700e76cf4562fd7"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.974.0/aoscompose-darwin-arm64"
      sha256 "79d0c5d78c0fdfd88959e3a6ccb0b23255b30d7db039d8de7700e76cf4562fd7"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.974.0/aosguard-darwin-arm64"
      sha256 "6a5e6bb008a478e5754cf377cc2c03f9fe25f11caf1e02834baf40ac061dbaf8"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.974.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "876dbabb82ab20a26f804868cbe47c40bbbe0c81446e53a57f3f18458b4f0014"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.974.0/aos-linux-amd64"
      sha256 "261e03253deeaea3042d5f15ffec3834d493b721e9d2cc4a7e585bbda07309f0"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.974.0/aoscompose-linux-amd64"
        sha256 "261e03253deeaea3042d5f15ffec3834d493b721e9d2cc4a7e585bbda07309f0"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.974.0/aosguard-linux-amd64"
        sha256 "1183ffa83a67289065c61f01ae471e71f0b06174007ab0295353d4751b249cdc"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.974.0/treehouse-linux-amd64"
        sha256 "83df14290d2df8eb9721bdbd72b5d4537f931d910552a9af0d0c18a1e0a26daa"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.974.0/aos-linux-arm64"
      sha256 "d22330c2a96c12b39a6df3410282e5e020971ab08b58ff7205fc5c4a5bb28c94"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.974.0/aoscompose-linux-arm64"
        sha256 "d22330c2a96c12b39a6df3410282e5e020971ab08b58ff7205fc5c4a5bb28c94"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.974.0/aosguard-linux-arm64"
        sha256 "c9591bd0166f8f5dcdbb268bb16ec084691ba9d8d9a37c095dce512d4c664a72"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.974.0/treehouse-linux-arm64"
        sha256 "0b3d30ae8b80a132ff1235285c23fe17de2c9e6f69316c0b6175cea0186004c1"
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
