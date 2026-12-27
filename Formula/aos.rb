class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1081.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1081.0/aos-darwin-arm64"
    sha256 "6ddccca7ac137b83f2ccddf5beb914e3034cbf67c763c6d3e85064018eef7db5"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1081.0/aoscompose-darwin-arm64"
      sha256 "6ddccca7ac137b83f2ccddf5beb914e3034cbf67c763c6d3e85064018eef7db5"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1081.0/aosguard-darwin-arm64"
      sha256 "b0d131868dd636491a0d72f2a7ca988a529396aca195e17096a2d97f8d62c58f"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1081.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "11dc53e83cbc6bb625b5968c0c6261be1647b4452e4eeb5b2c88b393729cdb0d"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1081.0/aos-linux-amd64"
      sha256 "9e86a9963d73bbc4bdf6bde0af3e798c3ee9d47e6f19866e08bfe5cb51ded8fa"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1081.0/aoscompose-linux-amd64"
        sha256 "9e86a9963d73bbc4bdf6bde0af3e798c3ee9d47e6f19866e08bfe5cb51ded8fa"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1081.0/aosguard-linux-amd64"
        sha256 "f5434f225de79e6adaf2a39e826bdd31bf65f4a23d8395b7993947ac22adec62"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1081.0/treehouse-linux-amd64"
        sha256 "5116b16fed05c1a13b3f2a0cd752b791362973fd62cd53f2adea55ddf4d88a41"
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
