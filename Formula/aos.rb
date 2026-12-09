class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.778.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.778.0/aos-darwin-arm64"
    sha256 "40e980abc2bcd9b89f72dd18d95006c62544f6ae2095ea6243fc7b4dca3d3b7a"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.778.0/aoscompose-darwin-arm64"
      sha256 "40e980abc2bcd9b89f72dd18d95006c62544f6ae2095ea6243fc7b4dca3d3b7a"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.778.0/aosguard-darwin-arm64"
      sha256 "da7c95e75c3857e7cf10d16310691cbc79fd8a71051714cdee3786f661b78b88"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.778.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "b6606dd626c521acabe4e7752d165851788bdfb592d4d5d21ee9f977ef6e5764"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.778.0/aos-linux-amd64"
      sha256 "214b59839cb35c98b3031cab50bf4443d06225e3194922b63082649062ef1ec3"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.778.0/aoscompose-linux-amd64"
        sha256 "214b59839cb35c98b3031cab50bf4443d06225e3194922b63082649062ef1ec3"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.778.0/aosguard-linux-amd64"
        sha256 "dabf14e0ca93d893a88cab0fe6f7368019dbb3bcbc7dbd51d4762aad94911e9c"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.778.0/treehouse-linux-amd64"
        sha256 "7020ca364e99d83a102565c40808e19facb34206600f8571a43540d7fb16e965"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.778.0/aos-linux-arm64"
      sha256 "a5ed2823a614ebf64f176378103abe156e79ca82d98dc1a5497b708fc5de7bdb"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.778.0/aoscompose-linux-arm64"
        sha256 "a5ed2823a614ebf64f176378103abe156e79ca82d98dc1a5497b708fc5de7bdb"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.778.0/aosguard-linux-arm64"
        sha256 "5c082ffc3a092145b5252f59e24ec55fd0e3fe8bc9a088469d1d9899f4c31af6"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.778.0/treehouse-linux-arm64"
        sha256 "62ee5db09f28bcfbc31ed566aa4abbf91c897db8fa03b2a17acf4f56a06035ac"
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
