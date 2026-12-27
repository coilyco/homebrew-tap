class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1102.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1102.0/aos-darwin-arm64"
    sha256 "730e36d85edf94a2b64394343051fbf606f44d1fd1f5bad8f04eef8861f5e472"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1102.0/aoscompose-darwin-arm64"
      sha256 "730e36d85edf94a2b64394343051fbf606f44d1fd1f5bad8f04eef8861f5e472"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1102.0/aosguard-darwin-arm64"
      sha256 "3b795ba5bd3b4163ab8b877cd8b2d20fe8846ed5639076a49a58e94f22f47e39"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1102.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "e344ad90f4f20bc8ed55f5f0491a229a69d9d3fc844e7bfe55fe60aed6999f77"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1102.0/aos-linux-amd64"
      sha256 "03ac90335bcfa2ad9431513e8c78f1a86ed16e3ae71ee36b0b9290d11202f902"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1102.0/aoscompose-linux-amd64"
        sha256 "03ac90335bcfa2ad9431513e8c78f1a86ed16e3ae71ee36b0b9290d11202f902"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1102.0/aosguard-linux-amd64"
        sha256 "1bcb5ab5d8646d34601199accc900c81fc9e217ffd2782bee083b9f5247f7d13"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1102.0/treehouse-linux-amd64"
        sha256 "98599a9e5d3ea5f4205160b600cbaef9c34bd0532f1e00926645654e6119590a"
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
