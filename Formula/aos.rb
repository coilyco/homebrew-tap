class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1204.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1204.0/aos-darwin-arm64"
    sha256 "deecc8e8e0ca3cb50d03b5641a3e2d6862ea5851f06f09bda65fb584a812a389"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1204.0/aoscompose-darwin-arm64"
      sha256 "deecc8e8e0ca3cb50d03b5641a3e2d6862ea5851f06f09bda65fb584a812a389"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1204.0/aosguard-darwin-arm64"
      sha256 "dba6fb799bc4f6e0e400eee78a2beb0490e2d488c4090235c9d8f02d5c650131"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1204.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "a44f9606b0a814d92d321abab7744c29d03c383e312c2175672e7661b208b5d4"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1204.0/aos-linux-amd64"
      sha256 "30a60f5f1dc32ab0ea5b531c547a1b7731ae40d64b4c39ae2c9f845024604236"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1204.0/aoscompose-linux-amd64"
        sha256 "30a60f5f1dc32ab0ea5b531c547a1b7731ae40d64b4c39ae2c9f845024604236"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1204.0/aosguard-linux-amd64"
        sha256 "004fb13c17043e84b3497d1b9fb3878039ae46c009b976fed1db055fb4f07556"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1204.0/treehouse-linux-amd64"
        sha256 "08d03dbd2493b2c1f7dd660e500edc14055d2f4ab1d9c8c07cb6552441f96f1f"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1204.0/aos-linux-arm64"
      sha256 "98c8b76fbe9d23c3ad1d357db1b94bc06bc4cc66a0039c8687fcf83f570a4a00"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1204.0/aoscompose-linux-arm64"
        sha256 "98c8b76fbe9d23c3ad1d357db1b94bc06bc4cc66a0039c8687fcf83f570a4a00"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1204.0/aosguard-linux-arm64"
        sha256 "20ed274d59106e9478432c6e5fffa2d20eeac497615e167dda14e83c4c35e34e"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1204.0/treehouse-linux-arm64"
        sha256 "8dd1324cdf80105f798222ddc80161defd83fc4dbaf114e74a7a6836b3634056"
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
