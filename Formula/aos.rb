class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.944.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.944.0/aos-darwin-arm64"
    sha256 "3b44093637915c61576d65dc2f8cc10e73cbbbeb44c067c85fbda76ddd7edf53"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.944.0/aoscompose-darwin-arm64"
      sha256 "3b44093637915c61576d65dc2f8cc10e73cbbbeb44c067c85fbda76ddd7edf53"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.944.0/aosguard-darwin-arm64"
      sha256 "6cac42d409d3e69c1fc25ebef2456fa6a984aa602673516c94b15219da765851"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.944.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "ec4f33bc21edcf4b55c749dd0cc90735d5ae3fc0894dcd186976fa785560ff41"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.944.0/aos-linux-amd64"
      sha256 "862cf43abbd2eac5d5049dad8ffc694ebf882e8a16a871c8247c2ad34353b977"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.944.0/aoscompose-linux-amd64"
        sha256 "862cf43abbd2eac5d5049dad8ffc694ebf882e8a16a871c8247c2ad34353b977"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.944.0/aosguard-linux-amd64"
        sha256 "2099c37879a4c70528b37b4ca306783cf3780f46cbaebe18b4cf2c997a2b92c7"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.944.0/treehouse-linux-amd64"
        sha256 "37937ba26813444251b797c596b1fa6f614c07a1413d156618778da188748f76"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.944.0/aos-linux-arm64"
      sha256 "c3bdb2a41e4adf82a39a72da3810cca4b51d8130406ab64f7682e9ce9938386f"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.944.0/aoscompose-linux-arm64"
        sha256 "c3bdb2a41e4adf82a39a72da3810cca4b51d8130406ab64f7682e9ce9938386f"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.944.0/aosguard-linux-arm64"
        sha256 "c73a024096fbae0f9ed108a3e9fc6fa32f875f45d0616cd51bdf2b879a341d9f"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.944.0/treehouse-linux-arm64"
        sha256 "3bebf69f5bc0f055e1433e3ba59837f262d9011e7a918a85be1b485ae94b3b77"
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
