class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.752.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.752.0/aos-darwin-arm64"
    sha256 "ace5b2f3aecda4dd45ee458114bcf6a5a65e0313e84635c60cb0951652622e3f"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.752.0/aoscompose-darwin-arm64"
      sha256 "ace5b2f3aecda4dd45ee458114bcf6a5a65e0313e84635c60cb0951652622e3f"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.752.0/aosguard-darwin-arm64"
      sha256 "86e4af722c54e91b3cf780378873bfe2f306441472c7713a52365ca228ad596b"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.752.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "1ef15862b2c801c29be5ca27abb4b05985b773775d5a64cc34dbef7d8e11fdab"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.752.0/aos-linux-amd64"
      sha256 "d42502a5f0265312f1eced210a3cc5ac630428d5ebc68127e1854f563bbb4aa2"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.752.0/aoscompose-linux-amd64"
        sha256 "d42502a5f0265312f1eced210a3cc5ac630428d5ebc68127e1854f563bbb4aa2"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.752.0/aosguard-linux-amd64"
        sha256 "442973424462f22155efec640f1b46d3ca2bbe2247270f47a730c6aa4f8c6264"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.752.0/treehouse-linux-amd64"
        sha256 "458b0bc2a1238cd11fe9f05688149af801f949530342184bb271a915bcbb2281"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.752.0/aos-linux-arm64"
      sha256 "c44786d9255a0b74c7db28670b91b8ee18a9f88694be39513702d9f4b1db507c"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.752.0/aoscompose-linux-arm64"
        sha256 "c44786d9255a0b74c7db28670b91b8ee18a9f88694be39513702d9f4b1db507c"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.752.0/aosguard-linux-arm64"
        sha256 "406c37b512cebe8aa361d8933cf59caba8f9a8ff5ac4af7699a830152b032151"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.752.0/treehouse-linux-arm64"
        sha256 "e1bc5d6c220d615bae355129e5c547c15a41a09779926e2af27153cfea3f061f"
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
