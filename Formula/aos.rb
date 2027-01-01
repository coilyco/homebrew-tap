class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1190.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1190.0/aos-darwin-arm64"
    sha256 "a4804600367a2103a0b098ec07b0d43d75de6145c8abf25862f48f55e01ecf85"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1190.0/aoscompose-darwin-arm64"
      sha256 "a4804600367a2103a0b098ec07b0d43d75de6145c8abf25862f48f55e01ecf85"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1190.0/aosguard-darwin-arm64"
      sha256 "1157c538a5d000575d2ea47a111e6170735f252966fa46ca2865fc7c9cc2f050"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1190.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "ff640c85013701377d283801361a7382fa61b0d0722d31e7d72c31e30a0b440c"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1190.0/aos-linux-amd64"
      sha256 "3d292c1a6fce14b3e62ec38585888ee4f6d0c00926363b7980143409685fecef"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1190.0/aoscompose-linux-amd64"
        sha256 "3d292c1a6fce14b3e62ec38585888ee4f6d0c00926363b7980143409685fecef"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1190.0/aosguard-linux-amd64"
        sha256 "d7d51f44291917e23236999d0fc739717d937daa6fffa39adf0ffb1a17a4c2dd"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1190.0/treehouse-linux-amd64"
        sha256 "7e30f647b9aaac632ee6693ccc565202f89b5be1a3fabfa35bf919270d261ec4"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1190.0/aos-linux-arm64"
      sha256 "5b51ed63b4e0b173a50f896697c657c5e356a264ef661d972217f596821c036f"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1190.0/aoscompose-linux-arm64"
        sha256 "5b51ed63b4e0b173a50f896697c657c5e356a264ef661d972217f596821c036f"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1190.0/aosguard-linux-arm64"
        sha256 "ee2da2f2655e1adaa56a4e095e7e27f4f2bb6d7579129977b5be59ea49449926"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1190.0/treehouse-linux-arm64"
        sha256 "42837f01b73b7644f8ce296c3aa3f1bcb971c754d8d9037e3945d1464fde99c0"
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
