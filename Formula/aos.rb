class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1029.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1029.0/aos-darwin-arm64"
    sha256 "5dc9beb88d811344037b3d74d287361afd6c244476c3f62b61441e49917e069f"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1029.0/aoscompose-darwin-arm64"
      sha256 "5dc9beb88d811344037b3d74d287361afd6c244476c3f62b61441e49917e069f"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1029.0/aosguard-darwin-arm64"
      sha256 "289ab2456a8cae18bca8d431f316d87fd4568882ecf47c2ba2c5ade5b273a5ff"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1029.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "e9a18bd90c1d1fcef295ab2db823b4c9fb7a7c1f229ee08020f6ec5798b1507f"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1029.0/aos-linux-amd64"
      sha256 "5e137e1f3f1e06590523dfeeac7142ac9d1f3f0e27b43e169ea0be8578cb6501"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1029.0/aoscompose-linux-amd64"
        sha256 "5e137e1f3f1e06590523dfeeac7142ac9d1f3f0e27b43e169ea0be8578cb6501"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1029.0/aosguard-linux-amd64"
        sha256 "ad74373c2309396c897c2fb359e70d4b015987c85e04b1900ebd316ff03c89b2"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1029.0/treehouse-linux-amd64"
        sha256 "7190c5376b4ebb9852c9d9cfcb88a252e4216a17b537e5b6f1d2f9f53113f961"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1029.0/aos-linux-arm64"
      sha256 "f03914d8b3537140ca77c69c38fb9bc1436467de64b1ddd038a4030191dbac9c"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1029.0/aoscompose-linux-arm64"
        sha256 "f03914d8b3537140ca77c69c38fb9bc1436467de64b1ddd038a4030191dbac9c"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1029.0/aosguard-linux-arm64"
        sha256 "74429eb21e47a7a8183f69f37c32d08a5a4a869b62274221543e00283d981537"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1029.0/treehouse-linux-arm64"
        sha256 "b6ab0b57f8d6d4b8cd8eedb41753bf7d393a09d0aaa7957bec97ad893f4b28b2"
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
