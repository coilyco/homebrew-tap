class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.925.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.925.0/aos-darwin-arm64"
    sha256 "a3c6198bf81f1a0094ae32a9c295ee24af44e4af88a09bb2ea8ae4d370a0f701"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.925.0/aoscompose-darwin-arm64"
      sha256 "a3c6198bf81f1a0094ae32a9c295ee24af44e4af88a09bb2ea8ae4d370a0f701"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.925.0/aosguard-darwin-arm64"
      sha256 "9b8e5700eed969578190dd0f7196e6a17fb9690299040585900fd879473773ff"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.925.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "972e4f42f3e937417add60c2f03d13854511cf14bdefefda0b4a0029e1b95d87"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.925.0/aos-linux-amd64"
      sha256 "bd357ee796e89a29ce28056469eaee40d8d439d8988d0538bd862c1ac5b8ba01"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.925.0/aoscompose-linux-amd64"
        sha256 "bd357ee796e89a29ce28056469eaee40d8d439d8988d0538bd862c1ac5b8ba01"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.925.0/aosguard-linux-amd64"
        sha256 "e4888099f8b0a956fca1dfa100c219616776ac410ada8324ffd002b7b4c0c659"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.925.0/treehouse-linux-amd64"
        sha256 "bcd38a2fe3e60e9c3c43c923e5104b43d9ae3e8b7074778a218f94e7679f1e6c"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.925.0/aos-linux-arm64"
      sha256 "aecca9b1a67e3aefe3b76f65500dfba888df9b067464bcabafbd29573ad0cc72"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.925.0/aoscompose-linux-arm64"
        sha256 "aecca9b1a67e3aefe3b76f65500dfba888df9b067464bcabafbd29573ad0cc72"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.925.0/aosguard-linux-arm64"
        sha256 "7f7e8fb6ce6bff3adea972f6f4f7428776079ea555bcbc38017c79e4d0dd3f59"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.925.0/treehouse-linux-arm64"
        sha256 "dce6436a86b5d25848182795ffc5b7444440f7720b8fdad26ed143e5ad5dad4c"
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
