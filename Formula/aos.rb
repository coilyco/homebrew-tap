class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1109.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1109.0/aos-darwin-arm64"
    sha256 "8806178a2a68081b792e6558f77bd65c6c75e20738d96aecee6dc969b4abf256"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1109.0/aoscompose-darwin-arm64"
      sha256 "8806178a2a68081b792e6558f77bd65c6c75e20738d96aecee6dc969b4abf256"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1109.0/aosguard-darwin-arm64"
      sha256 "88250e459f87a3ffda6e3f64166f2be9a4f7dbce7eaf596824490c366921edbc"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1109.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "be2669954ec4986f5052791fa28b6b40dadc6a9224c27fb9cfe2d8282a407e7c"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1109.0/aos-linux-amd64"
      sha256 "0e5abc8ad6eba65e5e737590d6575d1a11f636e3c13840979ae323ec03b77fc7"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1109.0/aoscompose-linux-amd64"
        sha256 "0e5abc8ad6eba65e5e737590d6575d1a11f636e3c13840979ae323ec03b77fc7"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1109.0/aosguard-linux-amd64"
        sha256 "4b723c05d32be64acefad14f59efb8916d7903b6b39b11ae5bd5fb2503590920"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1109.0/treehouse-linux-amd64"
        sha256 "748d12f24bc429046a0f06f12fee38d0a7bfd31588902e5d2dbda2fdc78116e2"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1109.0/aos-linux-arm64"
      sha256 "4948b67c0acd62e06d95a0ec3fc754615ea2bda00518e8762989d11892d0d5e7"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1109.0/aoscompose-linux-arm64"
        sha256 "4948b67c0acd62e06d95a0ec3fc754615ea2bda00518e8762989d11892d0d5e7"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1109.0/aosguard-linux-arm64"
        sha256 "d065b850cdc6ba82322055138b59271489296efc716a3f785db2b3e2352e9d6c"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1109.0/treehouse-linux-arm64"
        sha256 "cebd76d0d1ee1f94c1667904ccc2306e26f21306f10221770f86edb7f0f89942"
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
