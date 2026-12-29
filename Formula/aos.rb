class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1167.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1167.0/aos-darwin-arm64"
    sha256 "e91e57d4842d840f727ff872a38f7cad0c6e6d0b8b5515a70960bd5e5d082a90"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1167.0/aoscompose-darwin-arm64"
      sha256 "e91e57d4842d840f727ff872a38f7cad0c6e6d0b8b5515a70960bd5e5d082a90"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1167.0/aosguard-darwin-arm64"
      sha256 "c3fcc3cafad3effc33a466a3b285cddd3a1b43c3e1fa94e30af2ec9f0bf09132"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1167.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "7680047e529341b097c2fb362221c80d74d06d38fc5f3b5299d566fbbe73530b"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1167.0/aos-linux-amd64"
      sha256 "33f0b0954bc89725aa8a137dbb60dc2e512cbfd7ccdea74627e52b8815df294e"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1167.0/aoscompose-linux-amd64"
        sha256 "33f0b0954bc89725aa8a137dbb60dc2e512cbfd7ccdea74627e52b8815df294e"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1167.0/aosguard-linux-amd64"
        sha256 "286f536a13dc0c2d43bb8f67815ccb7ae101d675d360c3d8239cfcc29c9eae1f"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1167.0/treehouse-linux-amd64"
        sha256 "7c41775cda06a70baa5dd39dbf9c30048421ed2aaa5ff54cc9e0a22f05daa49d"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1167.0/aos-linux-arm64"
      sha256 "4cc1a8ed8c9ab7547343b836ed5164fd34f096287127ef1ace5daae93f9844e6"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1167.0/aoscompose-linux-arm64"
        sha256 "4cc1a8ed8c9ab7547343b836ed5164fd34f096287127ef1ace5daae93f9844e6"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1167.0/aosguard-linux-arm64"
        sha256 "ad90b95e0045f0eec86ba5ccf44df12a3404e3449026f5a3d918b9ccf013f208"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1167.0/treehouse-linux-arm64"
        sha256 "eac54ae12a8dd2e5138a2e94246ec7f9bcf9f4aca89936a17395cd2b80fb9b4c"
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
    # treectl is the command. treehouse and aterm are its aliases (COI-3338).
    bin.install_symlink bin/"treehouse" => "treectl"
    bin.install_symlink bin/"treehouse" => "aterm"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/aos version")
    assert_match version.to_s, shell_output("#{bin}/aoscompose version")
    assert_match version.to_s, shell_output("#{bin}/aoscomposed version")
    assert_match version.to_s, shell_output("#{bin}/aosguard --version")
    assert_match version.to_s, shell_output("#{bin}/treectl --version")
    assert_match version.to_s, shell_output("#{bin}/treehouse --version")
    assert_match version.to_s, shell_output("#{bin}/aterm --version")
  end
end
