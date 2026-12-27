class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1093.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1093.0/aos-darwin-arm64"
    sha256 "e35696a95c8f886d303af4fa913e92d0a1a5da7bc812c614ca59bff7a3824c0d"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1093.0/aoscompose-darwin-arm64"
      sha256 "e35696a95c8f886d303af4fa913e92d0a1a5da7bc812c614ca59bff7a3824c0d"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1093.0/aosguard-darwin-arm64"
      sha256 "4d29edef2a147c55e132a776f04a3ee9dd5bf528e88dac8db8c93fa4876013f1"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1093.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "b9871adc5f97bc79db974af213f2c655679a5cf5207f5d3ddf12ca0474d7d8af"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1093.0/aos-linux-amd64"
      sha256 "6971386d91ee56e737f115f0078ac241e4a6b72f20a90a95b2aeae055af145bd"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1093.0/aoscompose-linux-amd64"
        sha256 "6971386d91ee56e737f115f0078ac241e4a6b72f20a90a95b2aeae055af145bd"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1093.0/aosguard-linux-amd64"
        sha256 "07fbc1fd8f8988c7b4316de5755bcf70ac298b593be04bc3b2b5d30066ce1a02"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1093.0/treehouse-linux-amd64"
        sha256 "30792e0ed218b0fa722f0dba1a66ddf9116796d1b1a4b199d78bf2a7300064ab"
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
