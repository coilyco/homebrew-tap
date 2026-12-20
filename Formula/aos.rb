class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.997.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.997.0/aos-darwin-arm64"
    sha256 "4abac38c7cc51bf29e990f0eea37bfcf553751188efddef2803470d2f64868ec"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.997.0/aoscompose-darwin-arm64"
      sha256 "4abac38c7cc51bf29e990f0eea37bfcf553751188efddef2803470d2f64868ec"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.997.0/aosguard-darwin-arm64"
      sha256 "3d784cee74be29097a35c3be820f6539d361a9af565da4eea3f44e2a8f26e75c"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.997.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "b76a50c6d1a5a5764878aeef5ca4f3e2094418d933fc0f967e2b59cfdf38e71d"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.997.0/aos-linux-amd64"
      sha256 "98b7e9409f23ab49a9ea70aed71e42a79be2ddc8ac71b2af1fac7a3c1dcc0e94"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.997.0/aoscompose-linux-amd64"
        sha256 "98b7e9409f23ab49a9ea70aed71e42a79be2ddc8ac71b2af1fac7a3c1dcc0e94"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.997.0/aosguard-linux-amd64"
        sha256 "7b3f0123bcb8e14616bf386a9461ac049aea04a782ae1473b8fdc10e8e998852"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.997.0/treehouse-linux-amd64"
        sha256 "a43ef407612d048a6d20678bfe3f8d7dbda1ffc9b084e01da485cb47600d0c33"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.997.0/aos-linux-arm64"
      sha256 "68ec287c56b6567db3f0d21af9559a3896fa237d1519ce5970ba09c1e751fbab"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.997.0/aoscompose-linux-arm64"
        sha256 "68ec287c56b6567db3f0d21af9559a3896fa237d1519ce5970ba09c1e751fbab"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.997.0/aosguard-linux-arm64"
        sha256 "21f570906feba79450dc58eb75d0f1f04d22a55222d008b73ca2654ab1a3d5dd"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.997.0/treehouse-linux-arm64"
        sha256 "73ea39474cfc2df3d7e60bf68734f8d1b91183d5cab9a91fc8efff3c6ed0c2f2"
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
