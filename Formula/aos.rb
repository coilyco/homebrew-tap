class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1115.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1115.0/aos-darwin-arm64"
    sha256 "b6f201f96452d76e050c790aa182b418ae4ccf1e305ca9c271ab588a4d8974b4"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1115.0/aoscompose-darwin-arm64"
      sha256 "b6f201f96452d76e050c790aa182b418ae4ccf1e305ca9c271ab588a4d8974b4"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1115.0/aosguard-darwin-arm64"
      sha256 "89c35fae1cb861988b3f2feece225870df194a0bad84ea8e138833a573c58b46"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1115.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "ca5a481e64587375b9180774e5de48407c1f8700ec7c5608cc288fdcfea51fbb"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1115.0/aos-linux-amd64"
      sha256 "8ad71ec578a2edd4cd828856d7aab64344324648faca95848ebd84b90b75eae3"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1115.0/aoscompose-linux-amd64"
        sha256 "8ad71ec578a2edd4cd828856d7aab64344324648faca95848ebd84b90b75eae3"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1115.0/aosguard-linux-amd64"
        sha256 "b4d2c65bdfff2c182f9ff885533ebf53232d591c447f9a28ae70b870c8df498b"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1115.0/treehouse-linux-amd64"
        sha256 "0cb315dc73b2977c0f257540dcb0260758c9b270b11531b438d1973348a4c45e"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1115.0/aos-linux-arm64"
      sha256 "b717875df2d842a1920291fe06929a84d563bd58e2906794c9c997c2d3761328"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1115.0/aoscompose-linux-arm64"
        sha256 "b717875df2d842a1920291fe06929a84d563bd58e2906794c9c997c2d3761328"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1115.0/aosguard-linux-arm64"
        sha256 "6fd7a2c40bbbed73174d7224f534fba541ecc7713850b2f2d3912af85429a14b"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1115.0/treehouse-linux-arm64"
        sha256 "ebdcaa50e10e1381bb2337009767258e484d3ed043839fcb3c4c8a75dd1c09f5"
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
