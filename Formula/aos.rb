class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1090.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1090.0/aos-darwin-arm64"
    sha256 "984f7b1c595710f3d11a41d72861104197c77c76d80d598447e56ecb97183c22"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1090.0/aoscompose-darwin-arm64"
      sha256 "984f7b1c595710f3d11a41d72861104197c77c76d80d598447e56ecb97183c22"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1090.0/aosguard-darwin-arm64"
      sha256 "60eab2f26106a8515c8c926adf2e8232032f0c6c323b20d6fa3493e47dbd29d6"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1090.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "53a3028cdbf7efa4e772404cd37a14a80f6182e580efef6aab2207e22fac8895"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1090.0/aos-linux-amd64"
      sha256 "8593f690be5ad7f67c77a7c3369a7e5dc14e5cf714093605909fc9998e750791"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1090.0/aoscompose-linux-amd64"
        sha256 "8593f690be5ad7f67c77a7c3369a7e5dc14e5cf714093605909fc9998e750791"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1090.0/aosguard-linux-amd64"
        sha256 "eca764bbe68bf91b63d52b2325c057db93e2c5abdede0ac9353103756fffe811"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1090.0/treehouse-linux-amd64"
        sha256 "eeaefc99dfb540948e38fb4c5467b85158ce53f7809b79eb73852d11d804d8b3"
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
