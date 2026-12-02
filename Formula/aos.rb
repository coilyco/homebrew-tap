class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.756.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.756.0/aos-darwin-arm64"
    sha256 "f58e44430eccb48c83bdcec100090c4f5495f55084345b5d7f37b9de547735a4"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.756.0/aoscompose-darwin-arm64"
      sha256 "f58e44430eccb48c83bdcec100090c4f5495f55084345b5d7f37b9de547735a4"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.756.0/aosguard-darwin-arm64"
      sha256 "5daf3754cea2cfa585b170ac27c325e03f99b4ffd457a7721ad9bbc38f82dec4"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.756.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "c5ca874cb38bf2743698e0eda08aeb08dbfadb5a81f62192f67da6a0e0fb4a33"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.756.0/aos-linux-amd64"
      sha256 "0ebad348dd2c1d60f2a324824caba8ef18f7f580dde62a035aaa1432739326d1"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.756.0/aoscompose-linux-amd64"
        sha256 "0ebad348dd2c1d60f2a324824caba8ef18f7f580dde62a035aaa1432739326d1"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.756.0/aosguard-linux-amd64"
        sha256 "75c9fb334002dbe611d653705f63639d071003989c8bfcc693bb06b3660d08a8"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.756.0/treehouse-linux-amd64"
        sha256 "54547ac3e85756a609d340184467a1d47fe31102701f39dc0fcc1c12f607fc4d"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.756.0/aos-linux-arm64"
      sha256 "059db7a091cac24b1cb86ba1a0af6b86c3d22835ebcaef9629ff77e6722bf969"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.756.0/aoscompose-linux-arm64"
        sha256 "059db7a091cac24b1cb86ba1a0af6b86c3d22835ebcaef9629ff77e6722bf969"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.756.0/aosguard-linux-arm64"
        sha256 "3ec4b361a7ee43b6ef772e03ba9f5c45dc77c31c86584da0ae95652fb2c31918"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.756.0/treehouse-linux-arm64"
        sha256 "dc4c30f7571243513345dcbeac3ffbeb4a5746aaf76a21390afbebf393dbe0d8"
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
