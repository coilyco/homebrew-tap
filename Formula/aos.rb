class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.906.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.906.0/aos-darwin-arm64"
    sha256 "22e302b6a343a2ce02a71347da5933e0b3f9f21c52c611cd2ee16008a71f79f0"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.906.0/aoscompose-darwin-arm64"
      sha256 "22e302b6a343a2ce02a71347da5933e0b3f9f21c52c611cd2ee16008a71f79f0"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.906.0/aosguard-darwin-arm64"
      sha256 "0fb538bca0ec19d77513fb1f8bc13c61532cdb03b282222c6163f753a96d0f67"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.906.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "8fc90ee52777cfe1e7321702b1a71f7b9e8501e2f92b15583a79de7ea63a917e"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.906.0/aos-linux-amd64"
      sha256 "d6ac8db3606184f54c9605e86caf9e58eff8acfc0407e416a27ffa6efffc5abb"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.906.0/aoscompose-linux-amd64"
        sha256 "d6ac8db3606184f54c9605e86caf9e58eff8acfc0407e416a27ffa6efffc5abb"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.906.0/aosguard-linux-amd64"
        sha256 "a8037146fd43064c6272032583927219d409c6d7b92e207041157863cb4a1029"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.906.0/treehouse-linux-amd64"
        sha256 "6664e40e91128f8d973b126d8c42dee3d7dccc5120561e442884aa099c691ec9"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.906.0/aos-linux-arm64"
      sha256 "ed611c1eba33a8f1cd8c5551fa2c70bdf1203d1618cbd984c368a81b9552a168"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.906.0/aoscompose-linux-arm64"
        sha256 "ed611c1eba33a8f1cd8c5551fa2c70bdf1203d1618cbd984c368a81b9552a168"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.906.0/aosguard-linux-arm64"
        sha256 "5bbe781b88bcd88c0e556231f4a317466a7c192ce9c6a862e112b1d1e4e342c0"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.906.0/treehouse-linux-arm64"
        sha256 "6c9790e9d2c3febb88e6a37e7c31b710dc3794d54658d2b8ebfc8c66b33dd147"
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
