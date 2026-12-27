class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1066.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1066.0/aos-darwin-arm64"
    sha256 "b93ec8c38a50fb6ddf8f1eba503a493094bd1994e74eea60a6fe9af71cdb1e94"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1066.0/aoscompose-darwin-arm64"
      sha256 "b93ec8c38a50fb6ddf8f1eba503a493094bd1994e74eea60a6fe9af71cdb1e94"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1066.0/aosguard-darwin-arm64"
      sha256 "d75475a68d2559c200ce69203e1935827ee0cdf5303bd63113d182b0532337ae"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1066.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "e977d1728cfa06438bba75913cb0051a45be3acfe0e83234f133a7416d941aa5"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1066.0/aos-linux-amd64"
      sha256 "e6ca38b800947b7f4f2ce59ca749b94f41c733e4193c81edcd53bd6556609d6f"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1066.0/aoscompose-linux-amd64"
        sha256 "e6ca38b800947b7f4f2ce59ca749b94f41c733e4193c81edcd53bd6556609d6f"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1066.0/aosguard-linux-amd64"
        sha256 "fe19b449e2ac078dcfd6e27e784ab98ec5d806c5fa39dbbd9560136107140d8e"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1066.0/treehouse-linux-amd64"
        sha256 "31e1b2f86320d108b4c96b8760a04c052a8638324890681fbb7b6251c1dfec0a"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1066.0/aos-linux-arm64"
      sha256 "5e3d88e664ece5e9ebc7d03ec361f165314df89b6825b64c0049d6e5327e24e7"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1066.0/aoscompose-linux-arm64"
        sha256 "5e3d88e664ece5e9ebc7d03ec361f165314df89b6825b64c0049d6e5327e24e7"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1066.0/aosguard-linux-arm64"
        sha256 "88e7d9454641023ac7d1376829f2165a623b19815af3600aa6bb7082d9aab4ad"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1066.0/treehouse-linux-arm64"
        sha256 "4119fe39a123e568207f9f002813070047d5678a67b87d91e005f1037d7fa5a5"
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
