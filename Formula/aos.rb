class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.970.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.970.0/aos-darwin-arm64"
    sha256 "b2427c0c7d18430deb8a040afa03e3aaf8a60817283f81af691f5ca35b2e12b3"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.970.0/aoscompose-darwin-arm64"
      sha256 "b2427c0c7d18430deb8a040afa03e3aaf8a60817283f81af691f5ca35b2e12b3"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.970.0/aosguard-darwin-arm64"
      sha256 "b69e3344abd3a81684db7a049ff954edb15013b4b0f1b61b9eb70fe605b0670c"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.970.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "fda73bdfa02f0a4f9ff815e3597e398da9c509abe3fbf8add144ecaeb7525b04"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.970.0/aos-linux-amd64"
      sha256 "2b14eea68b30d5a562bfc824fd4ad00d4296ae81be6a390909c39af0b2747e31"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.970.0/aoscompose-linux-amd64"
        sha256 "2b14eea68b30d5a562bfc824fd4ad00d4296ae81be6a390909c39af0b2747e31"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.970.0/aosguard-linux-amd64"
        sha256 "070c7328881fdfa83576905816cf4c20296fb3e7ba414b3defdd5d1c4b99a05e"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.970.0/treehouse-linux-amd64"
        sha256 "d8557978528fe31de8da63504c38a7e71f0a0c484e8afe8f049376528b10686e"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.970.0/aos-linux-arm64"
      sha256 "5828bd000c28ef902f874a988e7f4e7460e40a09cd7b22f07cc1cf24df4504f8"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.970.0/aoscompose-linux-arm64"
        sha256 "5828bd000c28ef902f874a988e7f4e7460e40a09cd7b22f07cc1cf24df4504f8"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.970.0/aosguard-linux-arm64"
        sha256 "3e5188e17f593b573a84ee0b9ae6e2b4a9e1a3aac80fb512c10ed6dd68e571fa"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.970.0/treehouse-linux-arm64"
        sha256 "6330bfcab9994602eed9defbd75cc1743048e9b8d279d5d9ddb1418017847e81"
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
