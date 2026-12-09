class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.805.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.805.0/aos-darwin-arm64"
    sha256 "112968ecc9b600bf210fb8e14f51b53d8c81298142d51b45e8d95aa5ce6954c1"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.805.0/aoscompose-darwin-arm64"
      sha256 "112968ecc9b600bf210fb8e14f51b53d8c81298142d51b45e8d95aa5ce6954c1"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.805.0/aosguard-darwin-arm64"
      sha256 "066a7b402511b98e6fc55ecc0ee31a6cd9fdc06a8ae72ae85dddd85deb7d8ff1"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.805.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "91ac3767ee931f0ae58e445d79d59b0a12ba32a914982c83d2a30c383e275663"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.805.0/aos-linux-amd64"
      sha256 "e719a299542104972e164abe12301d03ed7fe76ccf19dac3d76fb927368af0e3"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.805.0/aoscompose-linux-amd64"
        sha256 "e719a299542104972e164abe12301d03ed7fe76ccf19dac3d76fb927368af0e3"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.805.0/aosguard-linux-amd64"
        sha256 "d37dbcf2ec628db00d1bbe3e43e289f98ee7d053bd6a38b35287c4818447619b"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.805.0/treehouse-linux-amd64"
        sha256 "543970a2687055e73e2a6cbe35a99b304191f7e0d0c4c14dd98c179d5e453190"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.805.0/aos-linux-arm64"
      sha256 "4d8298579716b52e3adb9dbbbcb0d732033fe75a1e270d210e95a54f1a1c1684"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.805.0/aoscompose-linux-arm64"
        sha256 "4d8298579716b52e3adb9dbbbcb0d732033fe75a1e270d210e95a54f1a1c1684"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.805.0/aosguard-linux-arm64"
        sha256 "6844a9e228fe6595a6b22136ee67b83e2216f445ae9dcf1b2b323969d2f6b6f1"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.805.0/treehouse-linux-arm64"
        sha256 "ecc19c81cd17376d79012bf51a0d3ec87b69187e1d052f269dcda3f0abf178e7"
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
