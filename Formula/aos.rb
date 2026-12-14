class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.919.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.919.0/aos-darwin-arm64"
    sha256 "3dc7ab61ed141b8242b31f122683c093927de98b6eefb9c35937f90e838b00f1"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.919.0/aoscompose-darwin-arm64"
      sha256 "3dc7ab61ed141b8242b31f122683c093927de98b6eefb9c35937f90e838b00f1"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.919.0/aosguard-darwin-arm64"
      sha256 "f031b58f703ffa9b29ba86abc59d6b99fee8e9aac2c2ba6ed9f592aeaa33c9a8"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.919.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "e36b2c623067361b0acf28d4633c931461a83aaa6dd666832bb822bd06027bfc"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.919.0/aos-linux-amd64"
      sha256 "40361947ec3d4c78f6d5a8166234b591070d930c4b214aa5366591ab2035ea25"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.919.0/aoscompose-linux-amd64"
        sha256 "40361947ec3d4c78f6d5a8166234b591070d930c4b214aa5366591ab2035ea25"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.919.0/aosguard-linux-amd64"
        sha256 "a937bd0c4ca18d1222a8253e480c1deb07899304ca23f6ec04fbc2a4bab4bff1"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.919.0/treehouse-linux-amd64"
        sha256 "34a2d20ebb03bdeb872c41accee7b686806c2de943a73ed427d5c65d8bbfb032"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.919.0/aos-linux-arm64"
      sha256 "c105299a1f158b95a4267395e0dc7f0e521c18a1cf1154a5e1ebcb8b3c53f47d"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.919.0/aoscompose-linux-arm64"
        sha256 "c105299a1f158b95a4267395e0dc7f0e521c18a1cf1154a5e1ebcb8b3c53f47d"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.919.0/aosguard-linux-arm64"
        sha256 "48b77418330eccf3c17d98565f65296c38ea1a9fe294d0b7e7fdc77b1828f7b9"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.919.0/treehouse-linux-arm64"
        sha256 "f1bb7e45d4df0fcdfc4812ec1129cbd8fae0d7a2509ad9a58a10b2c9e4255664"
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
