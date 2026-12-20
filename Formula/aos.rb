class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1038.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1038.0/aos-darwin-arm64"
    sha256 "f7dc8c5b34b4360a6717b09316324c71b1ae0c374b74f391f6bbdb66dadc5c80"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1038.0/aoscompose-darwin-arm64"
      sha256 "f7dc8c5b34b4360a6717b09316324c71b1ae0c374b74f391f6bbdb66dadc5c80"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1038.0/aosguard-darwin-arm64"
      sha256 "aa24205589bfd45824c61665076dd2cd34e1b8807c73a130cdc4194f0abc77cd"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1038.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "22c0870122dc404d3fded560403aab2138592b02244ea36ab1901999e457cf7f"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1038.0/aos-linux-amd64"
      sha256 "11a45a0a23681820e1bbfa7ffdaf2a2bc32d27f302279f929f9f04cc3aac6d84"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1038.0/aoscompose-linux-amd64"
        sha256 "11a45a0a23681820e1bbfa7ffdaf2a2bc32d27f302279f929f9f04cc3aac6d84"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1038.0/aosguard-linux-amd64"
        sha256 "d1e3b823d1b54526293ad94b1e28a7241ccbe068c737b9cd6efab9903b68d534"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1038.0/treehouse-linux-amd64"
        sha256 "eeb649ec99adc2fef060285c95df502be268954199bbe9ba318874c9562b7226"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1038.0/aos-linux-arm64"
      sha256 "b2483c1b937f1c920a0b4989c3dbd0c72191f867676ebdaf421135a3fd484d19"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1038.0/aoscompose-linux-arm64"
        sha256 "b2483c1b937f1c920a0b4989c3dbd0c72191f867676ebdaf421135a3fd484d19"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1038.0/aosguard-linux-arm64"
        sha256 "794a0f68a7e7cf532f546d875bb4a78f79bc31c29e55738a1f281d5393083ef0"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1038.0/treehouse-linux-arm64"
        sha256 "eeb303c360b934f2e6db46b5d949faffa82c064b7b18c554b4144b71784aa7fa"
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
