class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1058.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1058.0/aos-darwin-arm64"
    sha256 "aa2366a8aa5b2bf5c4aafe060e03820e790dbb1f384ef3cfb2ef3f653eb8eacb"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1058.0/aoscompose-darwin-arm64"
      sha256 "aa2366a8aa5b2bf5c4aafe060e03820e790dbb1f384ef3cfb2ef3f653eb8eacb"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1058.0/aosguard-darwin-arm64"
      sha256 "8e508b03d344af789fb627613751c523ee29cbd93d6e2ff2a44d0f54ff446bd2"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1058.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "191be3cf32c3315636bc0864bc087af726f98eb03cebb1d2030714781cbcefc8"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1058.0/aos-linux-amd64"
      sha256 "6b6ba02bddd653833b6483953495941f32dfe7a7bb66571adb80176f8d43918c"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1058.0/aoscompose-linux-amd64"
        sha256 "6b6ba02bddd653833b6483953495941f32dfe7a7bb66571adb80176f8d43918c"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1058.0/aosguard-linux-amd64"
        sha256 "576a4b0d9e0b65da4daffbbb91020f856145747f5994df301b28f335f6085d09"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1058.0/treehouse-linux-amd64"
        sha256 "a99b220c0e9a292ab886d70a2482cee6ec4d90d036bdd8f6963174a3e8073e42"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1058.0/aos-linux-arm64"
      sha256 "00f6148ff12fa5964d2f1815b1be1b85cf96ce994787ec209c5fd3425b950d6a"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1058.0/aoscompose-linux-arm64"
        sha256 "00f6148ff12fa5964d2f1815b1be1b85cf96ce994787ec209c5fd3425b950d6a"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1058.0/aosguard-linux-arm64"
        sha256 "5f89227243cb9839275bbc11de35424e4b949c60cf3ddfec0113c698079a8419"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1058.0/treehouse-linux-arm64"
        sha256 "63d94fda300ac9aad07a3a834ca50035b17a498f93cc400dc410148b5fce7492"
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
