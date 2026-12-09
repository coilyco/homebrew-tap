class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.784.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.784.0/aos-darwin-arm64"
    sha256 "eeb29ef0cbde380c54087151b4b9c75c0de0a911c19acd519d6bded441776c21"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.784.0/aoscompose-darwin-arm64"
      sha256 "eeb29ef0cbde380c54087151b4b9c75c0de0a911c19acd519d6bded441776c21"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.784.0/aosguard-darwin-arm64"
      sha256 "1920c746224f8c944a7f0cb4b57541d0c425a2037aa088f1fd3052f3c2fc85c9"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.784.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "e3b27cbcc1a47324c4e9c47f5f347e7c3a5c29e7f1476af410e3e6aacfeecfff"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.784.0/aos-linux-amd64"
      sha256 "2c62c959f57ee808e4734942b3aa70ba546e1bf9ef15f950698ec9ab10c9973b"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.784.0/aoscompose-linux-amd64"
        sha256 "2c62c959f57ee808e4734942b3aa70ba546e1bf9ef15f950698ec9ab10c9973b"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.784.0/aosguard-linux-amd64"
        sha256 "ce592fff54ee761fbc5a298902b254c32e64e9a6929d2439ee05042d2e8c5400"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.784.0/treehouse-linux-amd64"
        sha256 "f7b042be80d07ece48cd765b297d75c2be40ef713a86d3e8ee7234d40bc70a98"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.784.0/aos-linux-arm64"
      sha256 "8157b5ba302253a692f5475f82dba70d689a0bafc9dd29cf1f2b4979762bae5c"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.784.0/aoscompose-linux-arm64"
        sha256 "8157b5ba302253a692f5475f82dba70d689a0bafc9dd29cf1f2b4979762bae5c"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.784.0/aosguard-linux-arm64"
        sha256 "aca68353e335dc7cd863347641a5b6c0ac4e92336abcf2e53b65de7caa67657b"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.784.0/treehouse-linux-arm64"
        sha256 "7070e75c01193a75f653617d177295c5128963f6000d3f736695db4fb5d6d0e1"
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
