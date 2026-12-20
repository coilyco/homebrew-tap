class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1042.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1042.0/aos-darwin-arm64"
    sha256 "f904d98d87037ffa23c0cbe4ad59fafa1790efa6aad28f305ac91aadb7917c25"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1042.0/aoscompose-darwin-arm64"
      sha256 "f904d98d87037ffa23c0cbe4ad59fafa1790efa6aad28f305ac91aadb7917c25"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1042.0/aosguard-darwin-arm64"
      sha256 "fc0096fbda6783c1682f80f246b19dc2331aa60f757f31997e560595f6ea46da"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1042.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "f3ab9b10f7c7f88ebc55aee3f824924e5b61b54fd791f455497809f3f976ab89"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1042.0/aos-linux-amd64"
      sha256 "0a53922068ab03c41c9d1d53bb0940b0fd92934210abce161149ab30485aaa46"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1042.0/aoscompose-linux-amd64"
        sha256 "0a53922068ab03c41c9d1d53bb0940b0fd92934210abce161149ab30485aaa46"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1042.0/aosguard-linux-amd64"
        sha256 "763f3ebb86f991835bb099da589cedd67b009fe197faf000cf402cb5dd8f58c1"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1042.0/treehouse-linux-amd64"
        sha256 "267066ac8d8708f43d991b50e41ed8f7355b8438e726c06ffc4d546ac01a1c12"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1042.0/aos-linux-arm64"
      sha256 "df36d0b18f2dd0e66e46a9f94dfc0f78f4b7c80e6989b5fe345d898b65209db6"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1042.0/aoscompose-linux-arm64"
        sha256 "df36d0b18f2dd0e66e46a9f94dfc0f78f4b7c80e6989b5fe345d898b65209db6"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1042.0/aosguard-linux-arm64"
        sha256 "82ff599432f2a7dc5d34d8dcf5bb0dfce57cf976b4a6d2ee386c59b2b0a90eca"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1042.0/treehouse-linux-arm64"
        sha256 "32a1443c8e98be9bda3f7e0ac468307ac7dd6c2ef24c31488cc1400c163052be"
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
