class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.950.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.950.0/aos-darwin-arm64"
    sha256 "e02656d7dfd2272024963be4ae211865dd29cff9b1337e25c925ecadc9af9ab1"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.950.0/aoscompose-darwin-arm64"
      sha256 "e02656d7dfd2272024963be4ae211865dd29cff9b1337e25c925ecadc9af9ab1"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.950.0/aosguard-darwin-arm64"
      sha256 "b9b5d89e4592857eb4f8d4d51a6e2cc1c8eb53168eab7117dca67d942de2c1f6"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.950.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "c790202bcb606ca8b29812dd078918142d91fd3819b3b67f728a73bf227d1e03"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.950.0/aos-linux-amd64"
      sha256 "e0c70f062d914969428a123c7c768a63f57464b0fcf5cc274e624abdf6e51bf5"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.950.0/aoscompose-linux-amd64"
        sha256 "e0c70f062d914969428a123c7c768a63f57464b0fcf5cc274e624abdf6e51bf5"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.950.0/aosguard-linux-amd64"
        sha256 "5f29c6526f231d2015b9d023dcbfb98ac02f73c5a67bff5e5a1df02b0ac9c4a9"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.950.0/treehouse-linux-amd64"
        sha256 "b12341b392e343ba374df0f83f12465d0f6a72aee433740d809d8efb603235ad"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.950.0/aos-linux-arm64"
      sha256 "160bfd4a63b7e2c77ca5542b521fe89f4b9c8333b5256b7c0e04a7f10ba22cab"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.950.0/aoscompose-linux-arm64"
        sha256 "160bfd4a63b7e2c77ca5542b521fe89f4b9c8333b5256b7c0e04a7f10ba22cab"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.950.0/aosguard-linux-arm64"
        sha256 "03e2d23a739138f868f61309a020cdc24b3b4f20f05acece0cad2686492e413e"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.950.0/treehouse-linux-arm64"
        sha256 "4fe063ff52422eb814ffa2ff705e68eeaf234327dddd341f786729f9f403b375"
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
