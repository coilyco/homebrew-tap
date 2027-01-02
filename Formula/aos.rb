class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1210.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1210.0/aos-darwin-arm64"
    sha256 "755e65dce2c1866e0498f2cd1eb9d7cd8e0f2a17eed6f43ac8b978a46c7470b4"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1210.0/aoscompose-darwin-arm64"
      sha256 "755e65dce2c1866e0498f2cd1eb9d7cd8e0f2a17eed6f43ac8b978a46c7470b4"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1210.0/aosguard-darwin-arm64"
      sha256 "33efc8824a5e95df17bc12f8439687de1d5d358c3371e0f005937208631212d1"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1210.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "230366dad53e9742cc76c23a9583c686eca1b99fb2fda3f7e5a11df8374d3c80"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1210.0/aos-linux-amd64"
      sha256 "1b72d05b8c58e7b4bad1b47034f16a81d2945076bb355115768aa5ef3352d83b"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1210.0/aoscompose-linux-amd64"
        sha256 "1b72d05b8c58e7b4bad1b47034f16a81d2945076bb355115768aa5ef3352d83b"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1210.0/aosguard-linux-amd64"
        sha256 "9240c40c64a0bc8b36a0e15ad484947309d1cd9aafab3f86d09c40f81245b411"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1210.0/treehouse-linux-amd64"
        sha256 "91406799e75f9e4f82edcbad707c029cbb706f92c44bf7b7bc84212d3e0b1dfb"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1210.0/aos-linux-arm64"
      sha256 "1dd8781f61a2c40ee7aaec0cee9d1202aa87a9180c469f5a29741683386d269c"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1210.0/aoscompose-linux-arm64"
        sha256 "1dd8781f61a2c40ee7aaec0cee9d1202aa87a9180c469f5a29741683386d269c"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1210.0/aosguard-linux-arm64"
        sha256 "40688ce7f5b68e7a00e5ddab0815d34512a8da1ae1b35167a05715fc3818b616"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1210.0/treehouse-linux-arm64"
        sha256 "35f022de8b6a7f2195246dda9285549a911b5778ba05f87eb7c82d648f7fea42"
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
