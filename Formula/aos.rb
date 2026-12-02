class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.762.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.762.0/aos-darwin-arm64"
    sha256 "f76199fba18e828856f848aa76f842a0a317d0069319aa2a593576be82c0b7b6"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.762.0/aoscompose-darwin-arm64"
      sha256 "f76199fba18e828856f848aa76f842a0a317d0069319aa2a593576be82c0b7b6"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.762.0/aosguard-darwin-arm64"
      sha256 "fe467246de204152444e89b3dc953a9711993e4ed536abfe97d8d3c05cc560b7"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.762.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "f51c04c7a3d8912707d1c914310d72d7ab2748ae563626c0c0e2718d984b0868"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.762.0/aos-linux-amd64"
      sha256 "1aa7675250f0cd38494bbe50339646a57493b44806514021bb4a419582e4cf1e"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.762.0/aoscompose-linux-amd64"
        sha256 "1aa7675250f0cd38494bbe50339646a57493b44806514021bb4a419582e4cf1e"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.762.0/aosguard-linux-amd64"
        sha256 "32b258666e0bc19509c3049d3c0e6f818526f1977228755bc8d652f1b8596780"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.762.0/treehouse-linux-amd64"
        sha256 "87d5487339fa8dc111ecb70367c4f4e134f03ac1346e48c7e035a603e6539b1f"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.762.0/aos-linux-arm64"
      sha256 "5d7b2c2203d5965ccb40ae95bf514e832dd23af19e84c89356b13e56dec56044"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.762.0/aoscompose-linux-arm64"
        sha256 "5d7b2c2203d5965ccb40ae95bf514e832dd23af19e84c89356b13e56dec56044"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.762.0/aosguard-linux-arm64"
        sha256 "622caa82f57da8a32c571adf5158d58b75ff924c811797e1ab2764ffe9c1bf60"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.762.0/treehouse-linux-arm64"
        sha256 "3cf0453c7544c7257f9e5640096374cfa64d1d0a84877e5b7abfd16802c389cc"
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
