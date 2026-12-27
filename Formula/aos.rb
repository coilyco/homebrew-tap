class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1114.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1114.0/aos-darwin-arm64"
    sha256 "72b49fad5902cc1d2e10577acdf10583c8da47d7e2421d300ba5a366255a97bd"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1114.0/aoscompose-darwin-arm64"
      sha256 "72b49fad5902cc1d2e10577acdf10583c8da47d7e2421d300ba5a366255a97bd"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1114.0/aosguard-darwin-arm64"
      sha256 "b75465226199ec5e2edbc8dc967b7caebbcdd00f67158bc20ce595aaa882a64b"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1114.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "2f4997f5ca29709a27e02fed26abdd258fc27c706b7906a3117ad9b529b1a556"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1114.0/aos-linux-amd64"
      sha256 "4bec73e54405e56fe3cabb12a4bc9be813db9b3f289e188b358c814c23180fa3"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1114.0/aoscompose-linux-amd64"
        sha256 "4bec73e54405e56fe3cabb12a4bc9be813db9b3f289e188b358c814c23180fa3"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1114.0/aosguard-linux-amd64"
        sha256 "4dcd0cb08cc82187bef08f2df222bb040c06d14f65c661b2952300cf62334fcc"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1114.0/treehouse-linux-amd64"
        sha256 "8396819b464df0c0ad4c550ceea3b9a93440941e9b7f37527ff2910c1c1c8f97"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1114.0/aos-linux-arm64"
      sha256 "8f22ec23af02b36770cdbe729d59acea2770b899803c80ffecf3d2ba73ef5b10"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1114.0/aoscompose-linux-arm64"
        sha256 "8f22ec23af02b36770cdbe729d59acea2770b899803c80ffecf3d2ba73ef5b10"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1114.0/aosguard-linux-arm64"
        sha256 "622dd5d174c330cbf38e5e96bb9217cfd6006260dcdbf8fe47a59381ba3fd2a8"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1114.0/treehouse-linux-arm64"
        sha256 "76a2e552c95dba031ef9d1fe035f5e22f8f2d5de7feca1bf7aac9b58b470b044"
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
