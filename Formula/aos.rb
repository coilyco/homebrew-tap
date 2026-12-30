class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1189.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1189.0/aos-darwin-arm64"
    sha256 "175430b931788b4927177f27bf027e288dff6f05c369bf9bfc35fc7d3f3d5f1b"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1189.0/aoscompose-darwin-arm64"
      sha256 "175430b931788b4927177f27bf027e288dff6f05c369bf9bfc35fc7d3f3d5f1b"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1189.0/aosguard-darwin-arm64"
      sha256 "b5f601a6314812b92c5a7ff5a33e57c43416b29442537cf2afa22de817f237ae"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1189.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "21bb0f29627f9e609707a9c39fe663bce5ac8f99ddd9530af4329390d183cdac"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1189.0/aos-linux-amd64"
      sha256 "da1ed6302997a9c27336d4fe4e39fe5bf158f39ea7476c955fe7f9bb06eb1d96"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1189.0/aoscompose-linux-amd64"
        sha256 "da1ed6302997a9c27336d4fe4e39fe5bf158f39ea7476c955fe7f9bb06eb1d96"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1189.0/aosguard-linux-amd64"
        sha256 "13399d00e09b4803409bdd0b68a0eaf7f655f45674788972ae5dbc04995e5daa"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1189.0/treehouse-linux-amd64"
        sha256 "7c9d0f6f5831fe74ec43933547d0efcc76a8e7cfaf079244c05aff6e04d1b156"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1189.0/aos-linux-arm64"
      sha256 "e46ef0c29e27a5be83ff57998d124e0ed4c86b8e93992b781797304ba584ffee"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1189.0/aoscompose-linux-arm64"
        sha256 "e46ef0c29e27a5be83ff57998d124e0ed4c86b8e93992b781797304ba584ffee"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1189.0/aosguard-linux-arm64"
        sha256 "ebf5b78e9deb7c35cec441a6d73563712dad06e3b5b83fb08201684b2801729e"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1189.0/treehouse-linux-arm64"
        sha256 "59a75265f5d332047d9f2835527462c53f58cc51322a8bd13a84bac517a76af2"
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
