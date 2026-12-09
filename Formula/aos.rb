class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.809.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.809.0/aos-darwin-arm64"
    sha256 "9f46272e1a2166c3319dfa7ff6a0ddaf7017e530a2b2b2d0e577df70b1c5b9c5"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.809.0/aoscompose-darwin-arm64"
      sha256 "9f46272e1a2166c3319dfa7ff6a0ddaf7017e530a2b2b2d0e577df70b1c5b9c5"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.809.0/aosguard-darwin-arm64"
      sha256 "c74fad3dcaf2165627107a58b78e9b8172f078a792e313a7e1194b3c4c46f16c"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.809.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "3c036a50b06e6362d361a739c41be3fc1417440d7acd7d80f5048bf4e095b4ad"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.809.0/aos-linux-amd64"
      sha256 "a013391d8c1790712b791afadc636820ac604095576c722ef7f20b7c38277a8e"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.809.0/aoscompose-linux-amd64"
        sha256 "a013391d8c1790712b791afadc636820ac604095576c722ef7f20b7c38277a8e"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.809.0/aosguard-linux-amd64"
        sha256 "7ca2c3744443ac5e734670e1e948d6443d6e26d06d2a76ca42b5ab29344abda0"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.809.0/treehouse-linux-amd64"
        sha256 "d02d61289fc39c12185d5b671003508186dbd9193913c4feeba28a025be18cf8"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.809.0/aos-linux-arm64"
      sha256 "25266a534dc73950c94eea355fd467240d84ec9609fcda60a6608772855fedbd"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.809.0/aoscompose-linux-arm64"
        sha256 "25266a534dc73950c94eea355fd467240d84ec9609fcda60a6608772855fedbd"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.809.0/aosguard-linux-arm64"
        sha256 "14cfbd972262c8d42ee1e4491779e519b297c967f0e524a334785d828284126c"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.809.0/treehouse-linux-arm64"
        sha256 "718408d1041ee26373a5354070426a00f1abce9bc823da885676f60b17d34436"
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
