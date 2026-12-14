class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.850.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.850.0/aos-darwin-arm64"
    sha256 "656372f80bced74af08bd6b4f946b85c5d4207e92007800df7a347ba57ab778f"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.850.0/aoscompose-darwin-arm64"
      sha256 "656372f80bced74af08bd6b4f946b85c5d4207e92007800df7a347ba57ab778f"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.850.0/aosguard-darwin-arm64"
      sha256 "df6c534f5f756efba866ce954186d8317ba3211063e45b1bc6a25993886e1772"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.850.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "462fccc61e1eab83cea5439fb0c56fb389f65e794e1ab6f0d417264c96fc54a6"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.850.0/aos-linux-amd64"
      sha256 "8527b6f9cd09bc49078f41982608383a8566c6a868fcce5ac5de52de08355462"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.850.0/aoscompose-linux-amd64"
        sha256 "8527b6f9cd09bc49078f41982608383a8566c6a868fcce5ac5de52de08355462"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.850.0/aosguard-linux-amd64"
        sha256 "a2770f7bd4ab0c9ef6758f20fb05dc05a00fbc767d4b6226f23e46cb05cd8852"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.850.0/treehouse-linux-amd64"
        sha256 "9c682e4e2507e14e8ab53be05d515f5296194e3786bc147a99751df1c8846f90"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.850.0/aos-linux-arm64"
      sha256 "bf2a97e05aebbeba9ad031520705e3d06d065f4a10ec11f30c54d373d31eb39c"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.850.0/aoscompose-linux-arm64"
        sha256 "bf2a97e05aebbeba9ad031520705e3d06d065f4a10ec11f30c54d373d31eb39c"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.850.0/aosguard-linux-arm64"
        sha256 "513f1d2c9046354f9e7523d2db0af29e8f56042de1571397574e03db02367834"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.850.0/treehouse-linux-arm64"
        sha256 "0b6681f28d2d0fc3fb0cd22780da85e9ee23ab8ce47556ef3e470075ae0a24d5"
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
