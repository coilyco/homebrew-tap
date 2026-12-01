class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.749.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.749.0/aos-darwin-arm64"
    sha256 "b1ae95f967692ecdeac7342dd0a46ff9bbc7c448a632afe14e34e81ed863e6ad"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.749.0/aoscompose-darwin-arm64"
      sha256 "b1ae95f967692ecdeac7342dd0a46ff9bbc7c448a632afe14e34e81ed863e6ad"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.749.0/aosguard-darwin-arm64"
      sha256 "6cf743a4c732f7c8c13ee83514e1f733bb8e3908a81494c4d28469bbaec6b7ae"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.749.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "2dedcf717facfb2180e0b35a95b57a6f770ee74b607bccb04a9c4513f6c5b65b"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.749.0/aos-linux-amd64"
      sha256 "b3e9c618b7c07f1aff574226cc55e2e95077d40732072cb5c2252c10e622a3aa"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.749.0/aoscompose-linux-amd64"
        sha256 "b3e9c618b7c07f1aff574226cc55e2e95077d40732072cb5c2252c10e622a3aa"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.749.0/aosguard-linux-amd64"
        sha256 "78484cbb3a14c26060adbb12eeb2066c36c01a20770e79964890a8330c884dc5"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.749.0/treehouse-linux-amd64"
        sha256 "ae7dbfbe65ab7d12876e4674c9304fa5f0d2768c55776072b55ee77e43945840"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.749.0/aos-linux-arm64"
      sha256 "3e00f01c32ccb29c83c319d6428b713838e8c885501cefa38fb2a7f4911a1f04"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.749.0/aoscompose-linux-arm64"
        sha256 "3e00f01c32ccb29c83c319d6428b713838e8c885501cefa38fb2a7f4911a1f04"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.749.0/aosguard-linux-arm64"
        sha256 "880ea2f0628b99dd7b279b762bb258afadc55fa96081cd51069dadc5b3dd1975"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.749.0/treehouse-linux-arm64"
        sha256 "e466562df61b31e2fbf68e416c38eecb7729280a13dc613f67bb5978c01034dc"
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
