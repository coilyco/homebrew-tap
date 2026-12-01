class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.734.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.734.0/aos-darwin-arm64"
    sha256 "3338373641f19a54b07599120b2cae3bb96b0a34ab14980233fa27fcfb370b83"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.734.0/aoscompose-darwin-arm64"
      sha256 "3338373641f19a54b07599120b2cae3bb96b0a34ab14980233fa27fcfb370b83"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.734.0/aosguard-darwin-arm64"
      sha256 "e05ee8545eaf5444405d05b52ef59efb2843b368145f4ce2406ccd772740b536"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.734.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "801ad201ea4fa21190dc374aa232493dea5a4f860a04980f060c36c304b89c17"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.734.0/aos-linux-amd64"
      sha256 "58de4d373b5d6b265b7a8a54e2b436211a3a57915758357e984e0645d7d8d24b"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.734.0/aoscompose-linux-amd64"
        sha256 "58de4d373b5d6b265b7a8a54e2b436211a3a57915758357e984e0645d7d8d24b"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.734.0/aosguard-linux-amd64"
        sha256 "539b87aabfd977723242c9c18775871ed3098791678a37216901bb151a4c57d8"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.734.0/treehouse-linux-amd64"
        sha256 "5dd54b58f5ed43155b64697500e03436b22dd8c488c4286a19b3862e4039dcda"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.734.0/aos-linux-arm64"
      sha256 "c42c8c0b67b866f20c0153c31cd50260fbadb845a2ce7fadb998cbad27054cfc"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.734.0/aoscompose-linux-arm64"
        sha256 "c42c8c0b67b866f20c0153c31cd50260fbadb845a2ce7fadb998cbad27054cfc"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.734.0/aosguard-linux-arm64"
        sha256 "c115be2d407bb06b0b223b6d215c33b9e85dd32752383e5d40e78ba50134fcab"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.734.0/treehouse-linux-arm64"
        sha256 "6fa63ba8a2b7120e497de8f49560c3910adb82033881db68afc72f9965efd791"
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
