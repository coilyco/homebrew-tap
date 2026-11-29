class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.684.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.684.0/aos-darwin-arm64"
    sha256 "f0a409924d8ed0e1d1d7efd83eca2023461ad910d97384f10e29dc04142259d9"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.684.0/aoscompose-darwin-arm64"
      sha256 "f0a409924d8ed0e1d1d7efd83eca2023461ad910d97384f10e29dc04142259d9"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.684.0/aosguard-darwin-arm64"
      sha256 "6bd6736393a242f5b2ff002141cb631c9c34d4d3c25745d739985c2622add601"
    end
    resource "aterm" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.684.0/aterm-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "576d9d0efe374dea76cda74f1f83ef0a90c69df3ea5c9edbea0dc54b9cfa3412"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.684.0/aos-linux-amd64"
      sha256 "1aa8cf5525075df84a0e2e0799a71fa92f6b9b465494382e4f3d1df31ee24625"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.684.0/aoscompose-linux-amd64"
        sha256 "1aa8cf5525075df84a0e2e0799a71fa92f6b9b465494382e4f3d1df31ee24625"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.684.0/aosguard-linux-amd64"
        sha256 "8a5744e7645361ff77af257fa2b410d08273954efb778e3130495d22278b44d0"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.684.0/aterm-linux-amd64"
        sha256 "594be1f0960747f4dd132dbbc51a6de4e17a846b4be31ecaf67852eb2785476a"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.684.0/aos-linux-arm64"
      sha256 "52845fefd4baf8a113bd6eeab0e7458f5adf607240e860344a06b3a06f04f246"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.684.0/aoscompose-linux-arm64"
        sha256 "52845fefd4baf8a113bd6eeab0e7458f5adf607240e860344a06b3a06f04f246"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.684.0/aosguard-linux-arm64"
        sha256 "5f203f9113954eb653f2642c43d0195e5d8be5aef9dffc226fff12654751edaf"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.684.0/aterm-linux-arm64"
        sha256 "4e6e6cdd35e84f688a1799646c113fdc92d07b9bcf7a386b4eefd6c1443b2d3f"
      end
    end
  end

  def install
    bin.install Dir["aos-*"].first => "aos"
    resource("aoscompose").stage { bin.install Dir["aoscompose-*"].first => "aoscompose" }
    bin.install_symlink bin/"aoscompose" => "aoscomposed"
    resource("aosguard").stage { bin.install Dir["aosguard-*"].first => "aosguard" }
    # macOS installs the signed bundle, whole (:nounzip) because a stage would
    # step into it, and links bin/aterm to its executable. See docs/aos-cli.md.
    if OS.mac?
      resource("aterm").stage do
        system "tar", "-xzf", Dir["*.tar.gz"].first, "-C", prefix
      end
      bin.install_symlink prefix/"Treehouse.app/Contents/MacOS/aterm"
    else
      resource("aterm").stage { bin.install Dir["aterm-*"].first => "aterm" }
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/aos version")
    assert_match version.to_s, shell_output("#{bin}/aoscompose version")
    assert_match version.to_s, shell_output("#{bin}/aoscomposed version")
    assert_match version.to_s, shell_output("#{bin}/aosguard --version")
    assert_match version.to_s, shell_output("#{bin}/aterm --version")
  end
end
