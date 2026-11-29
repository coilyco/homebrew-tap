class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.719.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.719.0/aos-darwin-arm64"
    sha256 "464ddff4e31fb341b07e633b21c99b0ec873e0065e4c99c7527186201c13494b"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.719.0/aoscompose-darwin-arm64"
      sha256 "464ddff4e31fb341b07e633b21c99b0ec873e0065e4c99c7527186201c13494b"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.719.0/aosguard-darwin-arm64"
      sha256 "9357bc27043b959f40af0c5c8f97f7c87c456c06cb05acb23be218f40aff59fa"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.719.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "b9fcb96b2f226ec6b618378ec22e1c56e3d21bd775438ebc91a4785d95265125"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.719.0/aos-linux-amd64"
      sha256 "c175d3a8b3cfd5d367699e99be47102cf8797271be01a1ace98e5d4650ac27cd"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.719.0/aoscompose-linux-amd64"
        sha256 "c175d3a8b3cfd5d367699e99be47102cf8797271be01a1ace98e5d4650ac27cd"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.719.0/aosguard-linux-amd64"
        sha256 "62df5d5da546a1fcbdbc26a7e8994c08cbe564db8cea509e4f3678d5194eba1f"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.719.0/treehouse-linux-amd64"
        sha256 "e630d8d47d57f436d7fbdfbb83d4a4e5434a8e4e443ac72c31dcd6aa5d0a1e30"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.719.0/aos-linux-arm64"
      sha256 "1be4adfa56f49d19064e0864a58f25bb06b19a02fbd8c041a6f1e613154019a2"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.719.0/aoscompose-linux-arm64"
        sha256 "1be4adfa56f49d19064e0864a58f25bb06b19a02fbd8c041a6f1e613154019a2"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.719.0/aosguard-linux-arm64"
        sha256 "ad4926f63fe3e17dd25c6fbf237a0ac4a532f16dced7ca4b2e502dd8c636dbd3"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.719.0/treehouse-linux-arm64"
        sha256 "50898aaf98f7765093970b2cea807f828b1668421cc73014a3340df66999a53e"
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
