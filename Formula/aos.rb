class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1121.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1121.0/aos-darwin-arm64"
    sha256 "8ae9e0eb94050f03445b189f024648f54a0ed25e64d46cc742317d8a5eb41bae"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1121.0/aoscompose-darwin-arm64"
      sha256 "8ae9e0eb94050f03445b189f024648f54a0ed25e64d46cc742317d8a5eb41bae"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1121.0/aosguard-darwin-arm64"
      sha256 "b68382fc5289991f57868b6f53bcbf42907cac3dcadce273896de4312c9776fa"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1121.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "64cba802bb68e937fe13e421b4641e92e7897ab124bcf79d7683a2d42917ba05"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1121.0/aos-linux-amd64"
      sha256 "d6abf06c272d848fdf89620f2dac00ca0d10f061f20768a16e658ff42ac0ac83"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1121.0/aoscompose-linux-amd64"
        sha256 "d6abf06c272d848fdf89620f2dac00ca0d10f061f20768a16e658ff42ac0ac83"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1121.0/aosguard-linux-amd64"
        sha256 "7ba76f7ccb39990ea2bf96616d0c498c67cb159ca5adf7336566dbd172cba42e"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1121.0/treehouse-linux-amd64"
        sha256 "06c6c3bf12ff13899d81b47340c28203576ad2d38d82da678574ed70ca253232"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1121.0/aos-linux-arm64"
      sha256 "088af9a651b92bdfcd873510d1ed9195b899fd7d32cdb64848852c706b141f5c"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1121.0/aoscompose-linux-arm64"
        sha256 "088af9a651b92bdfcd873510d1ed9195b899fd7d32cdb64848852c706b141f5c"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1121.0/aosguard-linux-arm64"
        sha256 "0e3e25cf995f839eb3e9757bb2587e17deb4619d2c15ca1523139f472ef68b2c"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1121.0/treehouse-linux-arm64"
        sha256 "81a03257d7e16f4d419009090940092bf90fb7b30daf23a8ce42076e7999a7c1"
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
