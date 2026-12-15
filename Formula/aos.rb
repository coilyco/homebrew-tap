class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.922.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.922.0/aos-darwin-arm64"
    sha256 "7c45f68eae3fa62d4419af8c10805cf16e8670cc067e5e46b6906c83fa80c2e5"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.922.0/aoscompose-darwin-arm64"
      sha256 "7c45f68eae3fa62d4419af8c10805cf16e8670cc067e5e46b6906c83fa80c2e5"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.922.0/aosguard-darwin-arm64"
      sha256 "7b5cf4e6e2fe4308e48986cf15b11e3f5cfc4f9a9aebaaa241794f5fdf4c8102"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.922.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "f65bef358d2e9b1661bcbda81c1ddf42756d7e4d9217c424f9752ee6b2608517"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.922.0/aos-linux-amd64"
      sha256 "1e757989b2bad9b91dd3c417523b43ce4e0eb2e5c6e7063925a31c22359e3fbc"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.922.0/aoscompose-linux-amd64"
        sha256 "1e757989b2bad9b91dd3c417523b43ce4e0eb2e5c6e7063925a31c22359e3fbc"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.922.0/aosguard-linux-amd64"
        sha256 "77251215ec953a7481e1edee334314af5f28a1295da79f889feb8959569f2ba2"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.922.0/treehouse-linux-amd64"
        sha256 "7adfc33c62f96f45551346be92281ed918a23ff9d34f5873c3dcc636cb341bc3"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.922.0/aos-linux-arm64"
      sha256 "d6203d488904afc860e2179d63e54312ecbb80da8ff4c2f04782baa849635315"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.922.0/aoscompose-linux-arm64"
        sha256 "d6203d488904afc860e2179d63e54312ecbb80da8ff4c2f04782baa849635315"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.922.0/aosguard-linux-arm64"
        sha256 "117b9fd5bdfdc39934f28dc5bb07b294fd0659d2e4919cb0e7c8a0e6daef0023"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.922.0/treehouse-linux-arm64"
        sha256 "ba1ace60503c8d95c36a09e9e8fa3453d0e32eeea175cee7e84f012fe74620f1"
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
