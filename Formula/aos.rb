class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.757.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.757.0/aos-darwin-arm64"
    sha256 "36e386f8acf937d1196380904416ed62d58806e46a10ced13a2d7101a85745a0"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.757.0/aoscompose-darwin-arm64"
      sha256 "36e386f8acf937d1196380904416ed62d58806e46a10ced13a2d7101a85745a0"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.757.0/aosguard-darwin-arm64"
      sha256 "f301f21b1446437ef6106979a4edb28b5378a39a128a96665a7dd27cbb8897ef"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.757.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "495b1ebf952d351628d8dbfaba3173f3b2dac20da5cf59424ba7b21ee3546c2a"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.757.0/aos-linux-amd64"
      sha256 "f832b929992ad6a5877940c2aef2352249eed72b8f7f31b9a97086b3dfc2174f"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.757.0/aoscompose-linux-amd64"
        sha256 "f832b929992ad6a5877940c2aef2352249eed72b8f7f31b9a97086b3dfc2174f"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.757.0/aosguard-linux-amd64"
        sha256 "6fca4baadde04c8f1917544ac89a2c139f3fa59d6194f073f2a5bd68f3d351b6"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.757.0/treehouse-linux-amd64"
        sha256 "381a79c03fed6a1e3e0f093d05c20ffb1913ad8d0bc00937b7383acbad1dc81b"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.757.0/aos-linux-arm64"
      sha256 "6d017a79f5bb3e070fdd96464d3f973145c3e51465527ded026206f165800575"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.757.0/aoscompose-linux-arm64"
        sha256 "6d017a79f5bb3e070fdd96464d3f973145c3e51465527ded026206f165800575"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.757.0/aosguard-linux-arm64"
        sha256 "e88e5cbe9625418dace5b34d8674be65ff39374d0a00151e5b5d5a81f90d3204"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.757.0/treehouse-linux-arm64"
        sha256 "31cd6090b3e712b41edb2ea85f29c6e4bb904c35f74c22a178f21a410b1c5cc6"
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
