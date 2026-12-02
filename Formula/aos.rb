class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.759.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.759.0/aos-darwin-arm64"
    sha256 "c745b5d8da77a10925461d920876691611875da5c9e31bfa5a2eaeb2f893a4d1"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.759.0/aoscompose-darwin-arm64"
      sha256 "c745b5d8da77a10925461d920876691611875da5c9e31bfa5a2eaeb2f893a4d1"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.759.0/aosguard-darwin-arm64"
      sha256 "7712134272d67d36e9c3bf24e04844125555e8103d9e8d6abf4530beef429923"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.759.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "f1a948b217a59973aca297f1edcb57b4157fa4361dc57f3980ca5a49b37f19fa"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.759.0/aos-linux-amd64"
      sha256 "1b960d9c571ab0b3b5e550567b2f0776b235a1ee5d372c081059774846f8c21c"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.759.0/aoscompose-linux-amd64"
        sha256 "1b960d9c571ab0b3b5e550567b2f0776b235a1ee5d372c081059774846f8c21c"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.759.0/aosguard-linux-amd64"
        sha256 "fa16462a59f9e0008dcb55340a1996744ee0002fbe54d3b75e2929e8bc632d89"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.759.0/treehouse-linux-amd64"
        sha256 "d700ed1dd61434a4475597a0d0c066b03b824ca64f2fc56d4cb981a3dd8bd078"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.759.0/aos-linux-arm64"
      sha256 "60522384216e85be46b2566ff05a8d8d93f83af01a8a59713d1b7a7910dd798e"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.759.0/aoscompose-linux-arm64"
        sha256 "60522384216e85be46b2566ff05a8d8d93f83af01a8a59713d1b7a7910dd798e"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.759.0/aosguard-linux-arm64"
        sha256 "548f0c661ee1236b9393755f06918db9a51187f0399e0c97d4120fe0b6b58a87"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.759.0/treehouse-linux-arm64"
        sha256 "9cbd9a72aacd372a09794f96da6127f7b9a6ccccb627516ae3d5cd382c5dadb0"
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
