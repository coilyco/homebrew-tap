class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.991.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.991.0/aos-darwin-arm64"
    sha256 "8e9147d8409f8d8dec71c104fad5b3360f127262403a871e7eb7de1fc4b8db42"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.991.0/aoscompose-darwin-arm64"
      sha256 "8e9147d8409f8d8dec71c104fad5b3360f127262403a871e7eb7de1fc4b8db42"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.991.0/aosguard-darwin-arm64"
      sha256 "1f76435c21519e98b9388366f86ec9a257cd4db8ed28a869731eeb56286b25b6"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.991.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "d466e1bbdbeb01ddc3da086f96506aa9964a584271fb110997680c3a25e7f2f2"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.991.0/aos-linux-amd64"
      sha256 "c84c31341a6be09cef592adc1d1f968e6b9ccc7b0b6c872a2ba97d003c9bb80b"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.991.0/aoscompose-linux-amd64"
        sha256 "c84c31341a6be09cef592adc1d1f968e6b9ccc7b0b6c872a2ba97d003c9bb80b"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.991.0/aosguard-linux-amd64"
        sha256 "47a46200ea5d9f8a6f23f8b55628049faf3551b71875851607a79d6326f2e02c"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.991.0/treehouse-linux-amd64"
        sha256 "8071fef823cbb1a0c0041d94bfa327d3cadc1e79e044c032fe9fbf9ab51c3132"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.991.0/aos-linux-arm64"
      sha256 "066617db0baab32088c0b08ad28dd82e6efeac8f08a927c1d0b946154ea21fda"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.991.0/aoscompose-linux-arm64"
        sha256 "066617db0baab32088c0b08ad28dd82e6efeac8f08a927c1d0b946154ea21fda"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.991.0/aosguard-linux-arm64"
        sha256 "85f77730248a05098ced3309b35f03908e7fef1dabec8982c7ec3de5b5d38c43"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.991.0/treehouse-linux-arm64"
        sha256 "6e939da4e7422be7422ae48dfca25cd456d009620f3080629ab16b6864d6208d"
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
