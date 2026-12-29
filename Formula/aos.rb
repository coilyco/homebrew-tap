class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1151.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1151.0/aos-darwin-arm64"
    sha256 "714ada7d6509b303188e41edae7c17500ed0d9351ab3d76f2ad9782af071d122"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1151.0/aoscompose-darwin-arm64"
      sha256 "714ada7d6509b303188e41edae7c17500ed0d9351ab3d76f2ad9782af071d122"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1151.0/aosguard-darwin-arm64"
      sha256 "83e3bfd2ee38e55aceadcdd1c69b0b81ecfa2c30f12eaaca8ddca3f2b33c9be3"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1151.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "53ba85512e517b15b2decb3b5330d5d673c7f78c5bdaa6929ce4e552d3258afb"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1151.0/aos-linux-amd64"
      sha256 "c1723bee8565fc1c3e21b65b467f6620c7b8a1421f8a8785e97bcf1798d50786"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1151.0/aoscompose-linux-amd64"
        sha256 "c1723bee8565fc1c3e21b65b467f6620c7b8a1421f8a8785e97bcf1798d50786"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1151.0/aosguard-linux-amd64"
        sha256 "36af051810aa29d1158fa71c5b5586778a0beea4a4fb10493f085090a9127ca6"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1151.0/treehouse-linux-amd64"
        sha256 "1b89aa8b68a473e67593ea5155f275681be37e9d77d7cbf425ac66e1c9ed51eb"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1151.0/aos-linux-arm64"
      sha256 "93ed7c44b9974549d1ed085f0eb339418c3f49361d195f7b20137591c7656e5b"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1151.0/aoscompose-linux-arm64"
        sha256 "93ed7c44b9974549d1ed085f0eb339418c3f49361d195f7b20137591c7656e5b"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1151.0/aosguard-linux-arm64"
        sha256 "e8660de61e20a0ab4f4a1a681dc5482f4efd21a1b514a12aebd96e44a3da1ae8"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1151.0/treehouse-linux-arm64"
        sha256 "ae65cb8bd18dc28693e77bb0bb853c5b41401597b609f7f1898ff47402166cf5"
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
    # treectl is the command. treehouse and aterm are its aliases (COI-3338).
    bin.install_symlink bin/"treehouse" => "treectl"
    bin.install_symlink bin/"treehouse" => "aterm"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/aos version")
    assert_match version.to_s, shell_output("#{bin}/aoscompose version")
    assert_match version.to_s, shell_output("#{bin}/aoscomposed version")
    assert_match version.to_s, shell_output("#{bin}/aosguard --version")
    assert_match version.to_s, shell_output("#{bin}/treectl --version")
    assert_match version.to_s, shell_output("#{bin}/treehouse --version")
    assert_match version.to_s, shell_output("#{bin}/aterm --version")
  end
end
