class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.776.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.776.0/aos-darwin-arm64"
    sha256 "bda32f3524ee3d230bc796a425ab848ddf7e047a5c8f1a31034f9697973b0da2"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.776.0/aoscompose-darwin-arm64"
      sha256 "bda32f3524ee3d230bc796a425ab848ddf7e047a5c8f1a31034f9697973b0da2"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.776.0/aosguard-darwin-arm64"
      sha256 "321deb034a34fc5e9daf9586183151cbe0796a44a74d312ec88def47b1cd1acd"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.776.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "592a9cc5e8bf3007cacb5f45095364fae6a5b464029a2008178c176d806c7542"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.776.0/aos-linux-amd64"
      sha256 "80a4ac8cbdbc3a004aa787548a771888ed5b75f1dd272d9014ee5ae21078b011"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.776.0/aoscompose-linux-amd64"
        sha256 "80a4ac8cbdbc3a004aa787548a771888ed5b75f1dd272d9014ee5ae21078b011"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.776.0/aosguard-linux-amd64"
        sha256 "dcefaa46fcfc4412e7f820b81a834602f81f072c80ed5e230d13647bae184e17"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.776.0/treehouse-linux-amd64"
        sha256 "dc624d211c78a663298731e7b75b7796d8dd3f83697073f246ad493619cd6bec"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.776.0/aos-linux-arm64"
      sha256 "b4d2f78d45e0df5c524e21fa2c72a09128522eac272b833e275cba5be2f421a0"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.776.0/aoscompose-linux-arm64"
        sha256 "b4d2f78d45e0df5c524e21fa2c72a09128522eac272b833e275cba5be2f421a0"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.776.0/aosguard-linux-arm64"
        sha256 "da68a3125d8a1aa19b836a4b85fb6032dfdd85239f64aa12a077ba4509a5f5cb"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.776.0/treehouse-linux-arm64"
        sha256 "b0f4e75a3f8b9798bb1cbc0cf2d6111c0338c7af3540db823b20f6090db81189"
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
