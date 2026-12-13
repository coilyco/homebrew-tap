class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.834.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.834.0/aos-darwin-arm64"
    sha256 "16677e7fe25fb40b0c9f5b5adb0a2ebc971dad6481fbb0b4f3317a4aa7ee43a7"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.834.0/aoscompose-darwin-arm64"
      sha256 "16677e7fe25fb40b0c9f5b5adb0a2ebc971dad6481fbb0b4f3317a4aa7ee43a7"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.834.0/aosguard-darwin-arm64"
      sha256 "dc341c62606a25d553191e11d0372690e720922adc611d9309feebc38394bbd9"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.834.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "276f2a7dea3339d238ca4241831039c930d418baf96b1db3dfc38908a24caa81"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.834.0/aos-linux-amd64"
      sha256 "5b07517c7ec3cc9ca139a6416c2654f3e5f390b9ab8c8cf6b2fe88343cafaa33"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.834.0/aoscompose-linux-amd64"
        sha256 "5b07517c7ec3cc9ca139a6416c2654f3e5f390b9ab8c8cf6b2fe88343cafaa33"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.834.0/aosguard-linux-amd64"
        sha256 "610e99fc7c3fca62f14dc8b51866580270bd290d4e65df1230253c7803fb1be6"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.834.0/treehouse-linux-amd64"
        sha256 "e479461a47041ed1b814c2ec98a1b8a9e32e730aaa0886ac2783b8501f2d5337"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.834.0/aos-linux-arm64"
      sha256 "5044e65e25729190ce583c2d56a1e2cf877014e983c25659d2113ed21adffa6a"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.834.0/aoscompose-linux-arm64"
        sha256 "5044e65e25729190ce583c2d56a1e2cf877014e983c25659d2113ed21adffa6a"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.834.0/aosguard-linux-arm64"
        sha256 "2bb6ad42b6de4bd81e7747c8b400492bab0b8fcd6567622a019a06906f014633"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.834.0/treehouse-linux-arm64"
        sha256 "ea11f215d3e191db2deb5741a91c7e42b8a827bfbca461087841e411b94efe85"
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
