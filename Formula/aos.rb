class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1072.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1072.0/aos-darwin-arm64"
    sha256 "3bbc079512bbdec12ef9b9cef1d341fd9ac9bfddba0b0d093395b1da89739d06"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1072.0/aoscompose-darwin-arm64"
      sha256 "3bbc079512bbdec12ef9b9cef1d341fd9ac9bfddba0b0d093395b1da89739d06"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1072.0/aosguard-darwin-arm64"
      sha256 "7f78c47933f6e6aab6626054698c4861726ddb82dfaf572b530908a6361d416d"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1072.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "1583c403edad53d70d6b0a28e60413816c596c97590a5f1146eaf8b74a97e21f"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1072.0/aos-linux-amd64"
      sha256 "74cedd14b93421b8ca86d9cb14c4167e91025d38e1ac2986f7b20a7885cdd9e7"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1072.0/aoscompose-linux-amd64"
        sha256 "74cedd14b93421b8ca86d9cb14c4167e91025d38e1ac2986f7b20a7885cdd9e7"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1072.0/aosguard-linux-amd64"
        sha256 "596a1bd29c594f75146903274d3baec3d393d433f641d7b7f277fa3ab5c8be00"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1072.0/treehouse-linux-amd64"
        sha256 "e0145e7d795b8c0799f3632e3482559f16cc1dc748ddaf61f791ed8e43b7957d"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1072.0/aos-linux-arm64"
      sha256 "95fabf0245cc73bbd41bf69441b339542f0d803deece9616a656f7a9af969093"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1072.0/aoscompose-linux-arm64"
        sha256 "95fabf0245cc73bbd41bf69441b339542f0d803deece9616a656f7a9af969093"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1072.0/aosguard-linux-arm64"
        sha256 "a3b5bb7aad624805e5b6cb62a48bc5edc6d419866f3091605465ad52849455e3"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1072.0/treehouse-linux-arm64"
        sha256 "7d25e141cc222d49111f1aa2b10cc362e77193264ff388504737420ea8b82583"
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
