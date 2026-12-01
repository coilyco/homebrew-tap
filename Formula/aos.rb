class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.750.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.750.0/aos-darwin-arm64"
    sha256 "82915148d2cd4b11ebd841edcc1ddf3674df4df242b10dfa0480d5bf65c572f8"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.750.0/aoscompose-darwin-arm64"
      sha256 "82915148d2cd4b11ebd841edcc1ddf3674df4df242b10dfa0480d5bf65c572f8"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.750.0/aosguard-darwin-arm64"
      sha256 "21b25c9292feca643eee57590e5b5221bbc0d3e63c5e12cfcac34e9519b8095a"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.750.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "62edda63a26bd062be7dd356c5fd26b537c77ba2efa632974f26eef055348e14"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.750.0/aos-linux-amd64"
      sha256 "215a8119e866ee209979cbcaf1b49e1a994ee40a00cd1b87c9f3bf91bab2539b"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.750.0/aoscompose-linux-amd64"
        sha256 "215a8119e866ee209979cbcaf1b49e1a994ee40a00cd1b87c9f3bf91bab2539b"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.750.0/aosguard-linux-amd64"
        sha256 "ead50016186186f8621163848c29938ec1b79a2b2cacaf6025e3e1885b5d5ae3"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.750.0/treehouse-linux-amd64"
        sha256 "2fbafd976661acfdade8b1c03b3ab4682e32b4f3dbf7c09a4a28bbbec46ce033"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.750.0/aos-linux-arm64"
      sha256 "42900f72ca014177d780c8ed0d03e65ce6d3fcc616204f09d75b6986ff15618f"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.750.0/aoscompose-linux-arm64"
        sha256 "42900f72ca014177d780c8ed0d03e65ce6d3fcc616204f09d75b6986ff15618f"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.750.0/aosguard-linux-arm64"
        sha256 "953adec02fe38ea95b8d39929affab7f93a9d7071a8bb80f51e668583287cd83"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.750.0/treehouse-linux-arm64"
        sha256 "5220a008794644cacf68e0e24e1a0491d691e0fb55e9eb354bed9f889fc40e1b"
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
