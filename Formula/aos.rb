class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.878.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.878.0/aos-darwin-arm64"
    sha256 "559e16ce8ce5988e01d63a9948f86b37699ae67ecb60a53bbb599941a7d7dfaa"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.878.0/aoscompose-darwin-arm64"
      sha256 "559e16ce8ce5988e01d63a9948f86b37699ae67ecb60a53bbb599941a7d7dfaa"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.878.0/aosguard-darwin-arm64"
      sha256 "f22c96de38726695625785b21d72c709f4603fde343fd380b2bdde6d91c3529d"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.878.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "c456808d66ee20fcfed31f4d7a1bf95d858a4fe1d2b164d5b61e08cde0b7be61"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.878.0/aos-linux-amd64"
      sha256 "ae1aca7bf53e9916c586e8c7bd92280eed482df035f91339352b783aa5b9f55d"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.878.0/aoscompose-linux-amd64"
        sha256 "ae1aca7bf53e9916c586e8c7bd92280eed482df035f91339352b783aa5b9f55d"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.878.0/aosguard-linux-amd64"
        sha256 "8f23e1e96574948518818ff0c9b8c06eef35cef38dd626bb48296e5b6f6415ed"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.878.0/treehouse-linux-amd64"
        sha256 "baf163c755209653d23cf3193826c1b2acf9d4c6ebacb4d7dfc8ae4a4b02b518"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.878.0/aos-linux-arm64"
      sha256 "48c9a2f14ca86602de9a3040cacf1aea39edf1257bec310245fa4b65c88d6be2"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.878.0/aoscompose-linux-arm64"
        sha256 "48c9a2f14ca86602de9a3040cacf1aea39edf1257bec310245fa4b65c88d6be2"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.878.0/aosguard-linux-arm64"
        sha256 "03ccf249637f20d3b863304444b6b4041c7e92aa39505b09e054f142bdd64648"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.878.0/treehouse-linux-arm64"
        sha256 "81ded3c7b0eabc5d581e8f2b4c582a4cc91d1cbbf42912a2a1a47bc36c972a57"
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
