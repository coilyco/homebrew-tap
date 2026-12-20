class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.981.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.981.0/aos-darwin-arm64"
    sha256 "d1fdf7348cf03078d8e868957b6c388589601302568e6ee3721222d0870554e1"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.981.0/aoscompose-darwin-arm64"
      sha256 "d1fdf7348cf03078d8e868957b6c388589601302568e6ee3721222d0870554e1"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.981.0/aosguard-darwin-arm64"
      sha256 "bcd595fb0ceb1d0d6547cf5817760230978efcead7f6182edb2598b9a22ae482"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.981.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "ea27426fe80e2d018f4bfb5c0c84dbccdb0f2a4c9d0fe19ec954c09e80668023"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.981.0/aos-linux-amd64"
      sha256 "eeb3986a25a2ca1f05c302d15df1f3ac3208fe325afa6b1aba6199f3cb61377b"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.981.0/aoscompose-linux-amd64"
        sha256 "eeb3986a25a2ca1f05c302d15df1f3ac3208fe325afa6b1aba6199f3cb61377b"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.981.0/aosguard-linux-amd64"
        sha256 "b9314286a2f5270042a55bbb39ee66fbcc9b014a071f95287fdeee64bf70b2dc"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.981.0/treehouse-linux-amd64"
        sha256 "251350f20fa1f7c01265b54992485cdabb66bbab59faad670007501e17caf15d"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.981.0/aos-linux-arm64"
      sha256 "864965ca9fbfc2418fba87fad89811550c36f196f1e187748c0cb0872f3e1d1d"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.981.0/aoscompose-linux-arm64"
        sha256 "864965ca9fbfc2418fba87fad89811550c36f196f1e187748c0cb0872f3e1d1d"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.981.0/aosguard-linux-arm64"
        sha256 "4e2453a714570f98250ec48c2c61386ac137a3ecd167223cd038673f1b14a25a"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.981.0/treehouse-linux-arm64"
        sha256 "dde3d2ed43598cd5131e58cfff463af94bdbf7018833904dd9fe4b0210c0c61f"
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
