class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.722.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.722.0/aos-darwin-arm64"
    sha256 "48e3df3b2ba03789c805e56c3b13a4e2b870cbcaa1d49bdabfc0b7b7789b0232"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.722.0/aoscompose-darwin-arm64"
      sha256 "48e3df3b2ba03789c805e56c3b13a4e2b870cbcaa1d49bdabfc0b7b7789b0232"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.722.0/aosguard-darwin-arm64"
      sha256 "567421d72784949dbb570a18e83c1f7e66d04dc10c22bd50c814f4ddd839e430"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.722.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "adbd85ce1d20effd194f547d7e945049e063f72e24df27c9b2d1beeddb0b2ff3"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.722.0/aos-linux-amd64"
      sha256 "05522ff34a97efd4c8744e576350666c554f1aa886c6eca326a403eb61b0f7f1"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.722.0/aoscompose-linux-amd64"
        sha256 "05522ff34a97efd4c8744e576350666c554f1aa886c6eca326a403eb61b0f7f1"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.722.0/aosguard-linux-amd64"
        sha256 "adaac5aa75d1bd1640898696a290f30ced2d45b7dead0cb126a7065d56476ea0"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.722.0/treehouse-linux-amd64"
        sha256 "58e60597db724360213ad6a564cc8d9007f51edb8505b4ea562aec2510757b4d"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.722.0/aos-linux-arm64"
      sha256 "eb70c793b242050ad31f8b362247f9fc508faa941b57f7af59ba6724b49a7063"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.722.0/aoscompose-linux-arm64"
        sha256 "eb70c793b242050ad31f8b362247f9fc508faa941b57f7af59ba6724b49a7063"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.722.0/aosguard-linux-arm64"
        sha256 "7ee62123cf45adc3b7709ad3411f3b0bb6dc7db487678f231150510dfa6a2c14"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.722.0/treehouse-linux-arm64"
        sha256 "ba96605fea3804924d12030b5f87293be597f6d2aca8c7908a3f87770df24ec7"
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
