class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1045.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1045.0/aos-darwin-arm64"
    sha256 "eb5570069c074e5b97787aa7528495d4597e36af5c01e78a2677199df7153939"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1045.0/aoscompose-darwin-arm64"
      sha256 "eb5570069c074e5b97787aa7528495d4597e36af5c01e78a2677199df7153939"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1045.0/aosguard-darwin-arm64"
      sha256 "0cc46802a59b3a0cd78cb0199c06d342f0fdd3a12fa04605b818952a37537bdf"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1045.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "dfcaa7891a296f576db2ebb3ff34944f959e386221675c858d479c5dd4eb8829"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1045.0/aos-linux-amd64"
      sha256 "6b948ba5c47fe3851ee687b5a9b85c39a6b573abd39b0c2421430d95c276c64a"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1045.0/aoscompose-linux-amd64"
        sha256 "6b948ba5c47fe3851ee687b5a9b85c39a6b573abd39b0c2421430d95c276c64a"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1045.0/aosguard-linux-amd64"
        sha256 "10dd92525cc3a6ee5ab6213c116451e81a5eaac9fa5a01c47b966ac50c9f445f"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1045.0/treehouse-linux-amd64"
        sha256 "d0fcac792ae0cae97bab7cfc08d1a7b9062d2c95f94746617636c1a68cd5f2ed"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1045.0/aos-linux-arm64"
      sha256 "c95bf2ff7362ee33ff572e1958b45a23f1527fbb53693d1fce2f0986d8548db5"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1045.0/aoscompose-linux-arm64"
        sha256 "c95bf2ff7362ee33ff572e1958b45a23f1527fbb53693d1fce2f0986d8548db5"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1045.0/aosguard-linux-arm64"
        sha256 "b0a27e8167f82bb0f6f41a9f97789b20963ced8dd14546e016f43f4016ea2550"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1045.0/treehouse-linux-arm64"
        sha256 "840d4ceb6dff7af5f1af82299094009cfc192baef409e5e9588d370ae970f1ef"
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
