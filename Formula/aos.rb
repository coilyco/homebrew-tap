class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.943.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.943.0/aos-darwin-arm64"
    sha256 "afc7a8fd1fe84516dc8599a02c4ea45eb568b00610d8cf5b9554baec1f103c38"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.943.0/aoscompose-darwin-arm64"
      sha256 "afc7a8fd1fe84516dc8599a02c4ea45eb568b00610d8cf5b9554baec1f103c38"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.943.0/aosguard-darwin-arm64"
      sha256 "9533ed6931df51219b16c33e97f3f406c41c8a5e1f1a70c9c86dbaab9870d0d0"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.943.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "24aba73ea14e4335711abd2c9f5edbbd2173851c955e575ca6607de0ae21c481"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.943.0/aos-linux-amd64"
      sha256 "7cb702510fae280905f7421cfaa0a58b95cdd67c1cbd1768d815c2a67927c9d5"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.943.0/aoscompose-linux-amd64"
        sha256 "7cb702510fae280905f7421cfaa0a58b95cdd67c1cbd1768d815c2a67927c9d5"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.943.0/aosguard-linux-amd64"
        sha256 "6bf9de072cc91162c60c9bde5a7df6b3eae9d87bc5b4a24604a0fcd885fcf897"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.943.0/treehouse-linux-amd64"
        sha256 "06547dfaeeb366906446d98ba26030ff697bce102eb1716f9e2430876b371c44"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.943.0/aos-linux-arm64"
      sha256 "703587399856136ce4b3fb3af04b44d4dda9bc608efb20b7220143ebd5be3446"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.943.0/aoscompose-linux-arm64"
        sha256 "703587399856136ce4b3fb3af04b44d4dda9bc608efb20b7220143ebd5be3446"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.943.0/aosguard-linux-arm64"
        sha256 "386d2b89aae6f9c38c3c00275e4a4caa06179282225d5f82e824c5aa74908070"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.943.0/treehouse-linux-arm64"
        sha256 "3345130f26f53e354316d2e76a7e487a69004ff95cabc7b482ef9dd5f59a39f8"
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
