class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.887.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.887.0/aos-darwin-arm64"
    sha256 "3abfd987bc437bb3cc27c2a6b0d7db6676d696c937278abf8d8e3209631aa6bd"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.887.0/aoscompose-darwin-arm64"
      sha256 "3abfd987bc437bb3cc27c2a6b0d7db6676d696c937278abf8d8e3209631aa6bd"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.887.0/aosguard-darwin-arm64"
      sha256 "2b2b68c6b8545f06a7448407933706c21b20ed1e75f43e8570034e41527ba932"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.887.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "56424d3ed275e8bef7f5aeee07b6b9072dd1c18f7b7d4c6d5a4ed383cf4fe22d"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.887.0/aos-linux-amd64"
      sha256 "fb4e6ab3d80ce842ae1409cedadfaba47f83b28835cd72c8a335d865efaebbdb"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.887.0/aoscompose-linux-amd64"
        sha256 "fb4e6ab3d80ce842ae1409cedadfaba47f83b28835cd72c8a335d865efaebbdb"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.887.0/aosguard-linux-amd64"
        sha256 "106eaf9163ba693bda2bc0b2aba2687c66d91b6e0c56314bce1c881660824558"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.887.0/treehouse-linux-amd64"
        sha256 "1f43debb7ad5b0525dcb65629bf352489403b4f05e3ab2b3d776f0302a7d2ed6"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.887.0/aos-linux-arm64"
      sha256 "d086323d443a8e2590a19db6433f7a3ca02711f19e5a3227f8c56649329eec2e"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.887.0/aoscompose-linux-arm64"
        sha256 "d086323d443a8e2590a19db6433f7a3ca02711f19e5a3227f8c56649329eec2e"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.887.0/aosguard-linux-arm64"
        sha256 "92b6a2c8c575ef334daf327369b91a427ab9aa8db7932a9463b58cb21aa3c739"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.887.0/treehouse-linux-arm64"
        sha256 "aad962574a57bae75138d7f079d31074141abb669a5204701cc4eb39dbd7dde0"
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
