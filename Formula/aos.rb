class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.661.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.661.0/aos-darwin-arm64"
    sha256 "916c9b4748662c637fe7da9ce67ec36f9729c1d7f4fa942a955a2d5d9abd2eb9"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.661.0/aoscompose-darwin-arm64"
      sha256 "916c9b4748662c637fe7da9ce67ec36f9729c1d7f4fa942a955a2d5d9abd2eb9"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.661.0/aosguard-darwin-arm64"
      sha256 "ade0595c31bf9f75b9b09782cd49ad399ab7e3c59f69aef351bf134f4c4e0a81"
    end
    resource "aterm" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.661.0/aterm-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "90fba814c3b21e182bf44fb0f28a313b4c3106548ac221d5553be1194697f442"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.661.0/aos-linux-amd64"
      sha256 "4a57a34e9c0405f307ea06706940a35cf4e833b5ab69b88e492beb8c5fe1c7aa"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.661.0/aoscompose-linux-amd64"
        sha256 "4a57a34e9c0405f307ea06706940a35cf4e833b5ab69b88e492beb8c5fe1c7aa"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.661.0/aosguard-linux-amd64"
        sha256 "02f68e162c6838705789de9efddde9bf3f913400105a6023f29b6545b4f448f0"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.661.0/aterm-linux-amd64"
        sha256 "7e1bd318c33313169a30d1f8bf71c60b296bd4011cdc8663775f83eaf5239a70"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.661.0/aos-linux-arm64"
      sha256 "0884213a4d1d7ca585adc8e2510d5a98e3d730654359c3cc6d580f5c85c76161"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.661.0/aoscompose-linux-arm64"
        sha256 "0884213a4d1d7ca585adc8e2510d5a98e3d730654359c3cc6d580f5c85c76161"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.661.0/aosguard-linux-arm64"
        sha256 "b5136b6210e1cb7e7c9f168661be866562146f46fb0cc1a7b5fe0b1c63853d79"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.661.0/aterm-linux-arm64"
        sha256 "341b083ec90458b5ad09c0c355cce2668ad805992e299ae3264a172ae7fcfeb3"
      end
    end
  end

  def install
    bin.install Dir["aos-*"].first => "aos"
    resource("aoscompose").stage { bin.install Dir["aoscompose-*"].first => "aoscompose" }
    bin.install_symlink bin/"aoscompose" => "aoscomposed"
    resource("aosguard").stage { bin.install Dir["aosguard-*"].first => "aosguard" }
    # macOS installs the signed bundle, whole (:nounzip) because a stage would
    # step into it, and links bin/aterm to its executable. See docs/aos-cli.md.
    if OS.mac?
      resource("aterm").stage do
        system "tar", "-xzf", Dir["*.tar.gz"].first, "-C", prefix
      end
      bin.install_symlink prefix/"Treehouse.app/Contents/MacOS/aterm"
    else
      resource("aterm").stage { bin.install Dir["aterm-*"].first => "aterm" }
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/aos version")
    assert_match version.to_s, shell_output("#{bin}/aoscompose version")
    assert_match version.to_s, shell_output("#{bin}/aoscomposed version")
    assert_match version.to_s, shell_output("#{bin}/aosguard --version")
    assert_match version.to_s, shell_output("#{bin}/aterm --version")
  end
end
