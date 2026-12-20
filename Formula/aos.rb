class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.985.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.985.0/aos-darwin-arm64"
    sha256 "823c48f35074bd718ae3edc52a7cd924b23d197467c642f04d9a5400c8118ec8"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.985.0/aoscompose-darwin-arm64"
      sha256 "823c48f35074bd718ae3edc52a7cd924b23d197467c642f04d9a5400c8118ec8"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.985.0/aosguard-darwin-arm64"
      sha256 "4a1d73d60cd03f4427e092a2bf154290db8d646a26c96886c4dc39b9763864d3"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.985.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "76979c45d41800a98e0d9a4ff1411227817c7782e24b07a9d5b6266767e5ddcf"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.985.0/aos-linux-amd64"
      sha256 "a9307a3e6e6181eeb9376652606fe6d7e587aa384573927e51df65441af769f5"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.985.0/aoscompose-linux-amd64"
        sha256 "a9307a3e6e6181eeb9376652606fe6d7e587aa384573927e51df65441af769f5"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.985.0/aosguard-linux-amd64"
        sha256 "e2aa9a02a991d4e187150196b7624bd505e4470b892456780187b37369744860"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.985.0/treehouse-linux-amd64"
        sha256 "e607d3d22bb241353bb5995aa00792a9e5fa2c942a5ce98139808a778f341629"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.985.0/aos-linux-arm64"
      sha256 "a74183fca22f0e87952ebade105e25cc407078fb1b5d6dc802fe505041485883"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.985.0/aoscompose-linux-arm64"
        sha256 "a74183fca22f0e87952ebade105e25cc407078fb1b5d6dc802fe505041485883"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.985.0/aosguard-linux-arm64"
        sha256 "c8afdf614bd3bb4244e8e0ee5263990e7a5db696bccbcab4af392e96a66bdb85"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.985.0/treehouse-linux-arm64"
        sha256 "4becbf271d1976187a202a36848e3e6e1d44ecbe89a0b94dde973f37908b04f6"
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
