class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.928.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.928.0/aos-darwin-arm64"
    sha256 "4a13c1990c81429076d52b37b6d9b98dacbd1d32529503b0574993d759072d07"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.928.0/aoscompose-darwin-arm64"
      sha256 "4a13c1990c81429076d52b37b6d9b98dacbd1d32529503b0574993d759072d07"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.928.0/aosguard-darwin-arm64"
      sha256 "8854a16545c8f6dc2ac8ca9b7146cb9bdafe7fc1fabbf4253faa56277dc7ba34"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.928.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "3b37866fdcca2c2b9b06464066645a2585d91707079772ad40e4f182f07907ae"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.928.0/aos-linux-amd64"
      sha256 "50631e44f3cb10e3dae032a16371c6c3fce75c49656ae084b341cea797740b8b"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.928.0/aoscompose-linux-amd64"
        sha256 "50631e44f3cb10e3dae032a16371c6c3fce75c49656ae084b341cea797740b8b"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.928.0/aosguard-linux-amd64"
        sha256 "a491888eac32f623624edde99ec7cc02059465d8029ad5cdf5b46d6fd06a9c6f"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.928.0/treehouse-linux-amd64"
        sha256 "3b13100223fbbbafc29521eedaa28d4d953a0e14c87c7243c2f62543bb9c5cbd"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.928.0/aos-linux-arm64"
      sha256 "2941067b9cd87d7eda9302a075dcd028bf27bd2f0462081adb5b225f12942cfe"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.928.0/aoscompose-linux-arm64"
        sha256 "2941067b9cd87d7eda9302a075dcd028bf27bd2f0462081adb5b225f12942cfe"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.928.0/aosguard-linux-arm64"
        sha256 "c2d8c23fc841eaabc4d13e343c8474d7c85023a235dd9643995c569f2885bb33"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.928.0/treehouse-linux-arm64"
        sha256 "c8c65a39e231402da3eab4cb3489ee5d7b760d3454be060a6457f512411cf33b"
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
