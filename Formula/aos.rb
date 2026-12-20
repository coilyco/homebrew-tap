class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.987.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.987.0/aos-darwin-arm64"
    sha256 "5386822b6ba1e44236beec700128c6481c137d7dacef1d83216c3d5df0f7aa70"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.987.0/aoscompose-darwin-arm64"
      sha256 "5386822b6ba1e44236beec700128c6481c137d7dacef1d83216c3d5df0f7aa70"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.987.0/aosguard-darwin-arm64"
      sha256 "f3b35fb9a51d8b28c39960f20b4dca66d88037cfc7b4ed04b8c6a5d635f839a1"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.987.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "3bad12ff3c03633df958705fff15d474231e6e0237d75466fe3ae53b7acd8b4d"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.987.0/aos-linux-amd64"
      sha256 "066c1bc3918370719c5b053596e2034329f2f972a1088e96b915642ae5094407"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.987.0/aoscompose-linux-amd64"
        sha256 "066c1bc3918370719c5b053596e2034329f2f972a1088e96b915642ae5094407"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.987.0/aosguard-linux-amd64"
        sha256 "3ecfd652c5a76a0bb0cdca2c69e0af8357c5c2424eeb35b48291b298480452bd"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.987.0/treehouse-linux-amd64"
        sha256 "5f6b936c2d3bd29e7ab4cf4a82b722f00a54a34523321f15e414dc5b32cbd698"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.987.0/aos-linux-arm64"
      sha256 "0d9e03121f0aed5625b01f6c1b15cdf0efbe7cea502099abb31e5e7bcb724653"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.987.0/aoscompose-linux-arm64"
        sha256 "0d9e03121f0aed5625b01f6c1b15cdf0efbe7cea502099abb31e5e7bcb724653"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.987.0/aosguard-linux-arm64"
        sha256 "1bf4542a3b3f1a84860318f3bf6ef5e83eae4d46618db98e9141ff86e2868bcf"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.987.0/treehouse-linux-arm64"
        sha256 "7285434cd88a75d5df2f47b7493d591fee43e7e57aea079294243169f159376f"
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
