class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.717.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.717.0/aos-darwin-arm64"
    sha256 "e92684b40c092a8e8c39df09000906086ebc3e2a4166041a611e4a22ec5c03e4"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.717.0/aoscompose-darwin-arm64"
      sha256 "e92684b40c092a8e8c39df09000906086ebc3e2a4166041a611e4a22ec5c03e4"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.717.0/aosguard-darwin-arm64"
      sha256 "41e98110dff1a9af6aabda1a82ea38af0510725ebdabe4b8069d63cc21a58e20"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.717.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "fd3c698f40a21f1362ce9ae9130dc5f8b89776209b58f49bba61394c804cce89"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.717.0/aos-linux-amd64"
      sha256 "b81bbcf4fbb1c24a146fca36c30548e70df48549a01934debcee3897eb9cd6bb"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.717.0/aoscompose-linux-amd64"
        sha256 "b81bbcf4fbb1c24a146fca36c30548e70df48549a01934debcee3897eb9cd6bb"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.717.0/aosguard-linux-amd64"
        sha256 "8843119db49dab94f6af29e4b1b113816344caf5783d12590c057074462cf697"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.717.0/treehouse-linux-amd64"
        sha256 "b916f09eb2c85e552d49aa8f8377aa694b6d8e2c8d96cb914e81d652ac54f9bc"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.717.0/aos-linux-arm64"
      sha256 "c176fbd33a248b8915fbf2ca48accc5f32c4cf6a48965a86f13ecc39f4791704"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.717.0/aoscompose-linux-arm64"
        sha256 "c176fbd33a248b8915fbf2ca48accc5f32c4cf6a48965a86f13ecc39f4791704"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.717.0/aosguard-linux-arm64"
        sha256 "7f2c3d36627692e8f17dc0620a995c06d73653dbfc89799887deb653f9cff76a"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.717.0/treehouse-linux-arm64"
        sha256 "011ac60a8feba9e002379fc92517bc56355ff8ea0bcb7d4c2d76be524a31714b"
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
