class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1059.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1059.0/aos-darwin-arm64"
    sha256 "89556981c75a32459f17d466b87cd44791e8dd53f5771d447144a5cef2ef76f0"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1059.0/aoscompose-darwin-arm64"
      sha256 "89556981c75a32459f17d466b87cd44791e8dd53f5771d447144a5cef2ef76f0"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1059.0/aosguard-darwin-arm64"
      sha256 "22de8b700e2294462296c898e4c317891893f17b4ea48f27ceba63e1d8585235"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1059.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "9e54afe48ffa7674f8b0fb14e01ccd72e80f65c0fbab1d6f00cc2097c4e86270"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1059.0/aos-linux-amd64"
      sha256 "48127cb2257e039c4c5d1346b914b940a63f914302dd43913dd2358261ff9372"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1059.0/aoscompose-linux-amd64"
        sha256 "48127cb2257e039c4c5d1346b914b940a63f914302dd43913dd2358261ff9372"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1059.0/aosguard-linux-amd64"
        sha256 "649d4f8a6bafa0e9cb46f0e0ed5fb1a6ce33a16a2d2a7fb961628897b7841220"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1059.0/treehouse-linux-amd64"
        sha256 "7215293b96a62a264cb3f41a27b1f0dd8f72917dfe0af8359a31262cc7556814"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1059.0/aos-linux-arm64"
      sha256 "524bc63917d866cda939f7591cc4720638b11af6472763c8c002e29fb73ea843"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1059.0/aoscompose-linux-arm64"
        sha256 "524bc63917d866cda939f7591cc4720638b11af6472763c8c002e29fb73ea843"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1059.0/aosguard-linux-arm64"
        sha256 "b0a10acc11183fea045df7293641f89cda38243f716af160bc4b76b3ca7a9161"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1059.0/treehouse-linux-arm64"
        sha256 "4016078e81756899cea3c49b1f683c5f672f1171191d6f765d12594c96a45d79"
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
