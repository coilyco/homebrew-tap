class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.990.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.990.0/aos-darwin-arm64"
    sha256 "3f7791979c30cba53293a077306279f502a1bff0b3bc048749e1875dd4779091"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.990.0/aoscompose-darwin-arm64"
      sha256 "3f7791979c30cba53293a077306279f502a1bff0b3bc048749e1875dd4779091"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.990.0/aosguard-darwin-arm64"
      sha256 "5692b37bfc634b820bc8a71d0570601300614109b45973d1dcdd30bf2c02959a"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.990.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "fe40c26be52e0fa7ea1248525162734cf89bb67ec19e356a6e5839a95f2b32d5"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.990.0/aos-linux-amd64"
      sha256 "95f37f4834014258bcf2ac0dcdaade2ead71b9bb798ce157163dfec26542022f"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.990.0/aoscompose-linux-amd64"
        sha256 "95f37f4834014258bcf2ac0dcdaade2ead71b9bb798ce157163dfec26542022f"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.990.0/aosguard-linux-amd64"
        sha256 "b1bd0edc06783ca2acad8a8d5e1c3ced7c865cdfc8facd23c4c5f3731b6c947b"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.990.0/treehouse-linux-amd64"
        sha256 "6cf86b6795a93b77c1baf1ac748b08e8e75587edb4f961d3ab0b179e1957731c"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.990.0/aos-linux-arm64"
      sha256 "bf6396637c02252d5a8d0e927d2e755fa4977cb91e3dd7943209514e2fa22b49"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.990.0/aoscompose-linux-arm64"
        sha256 "bf6396637c02252d5a8d0e927d2e755fa4977cb91e3dd7943209514e2fa22b49"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.990.0/aosguard-linux-arm64"
        sha256 "85776426687ee48d9b4d1e8e4e09471a6bc82dcafeb516d4d814648909376e01"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.990.0/treehouse-linux-arm64"
        sha256 "992bfc40e933a632155354ceb5a992d625f3eea1c60e8ad947aa6b8605b248e8"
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
