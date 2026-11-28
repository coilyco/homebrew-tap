class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.663.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.663.0/aos-darwin-arm64"
    sha256 "593644013f16a1a864aefcafc2fa910b3cfe964a18980148e1dc3134e43d84b8"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.663.0/aoscompose-darwin-arm64"
      sha256 "593644013f16a1a864aefcafc2fa910b3cfe964a18980148e1dc3134e43d84b8"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.663.0/aosguard-darwin-arm64"
      sha256 "773ea1009c2a947ac6825bf4cd07d66a01c245733cf81af8337f001c218be8b0"
    end
    resource "aterm" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.663.0/aterm-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "1a5c59026c1d28a227c81f25501f5bd240583dc92bb6f77926fec30cf950cd5f"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.663.0/aos-linux-amd64"
      sha256 "9655d5053f0ed3481f5d00f1d7136b6fb4f15dcc137463115ef756cc419779c7"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.663.0/aoscompose-linux-amd64"
        sha256 "9655d5053f0ed3481f5d00f1d7136b6fb4f15dcc137463115ef756cc419779c7"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.663.0/aosguard-linux-amd64"
        sha256 "1173b94b52a4ec7eb5611d0180e842acf63a0665e11a00d2514b060c309cb8a7"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.663.0/aterm-linux-amd64"
        sha256 "7c10bc863fa92dab048259e569a6a779f7c1e5205c20a5856f220cb2d22e6353"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.663.0/aos-linux-arm64"
      sha256 "2a262f6f127515be514c1270987d44330ae3fe590afd09825d83ca244854b11a"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.663.0/aoscompose-linux-arm64"
        sha256 "2a262f6f127515be514c1270987d44330ae3fe590afd09825d83ca244854b11a"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.663.0/aosguard-linux-arm64"
        sha256 "5fb2c5f588aaef628048e53e65ba516ce00783214c888a4355c1c5ac473c1970"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.663.0/aterm-linux-arm64"
        sha256 "97be56af080d10aef18620721df1b43ee44d5cd09c75f88494ad59aa56b37e77"
      end
    end
  end

  def install
    bin.install Dir["aos-*"].first => "aos"
    resource("aoscompose").stage { bin.install Dir["aoscompose-*"].first => "aoscompose" }
    bin.install_symlink bin/"aoscompose" => "aoscomposed"
    resource("aosguard").stage { bin.install Dir["aosguard-*"].first => "aosguard" }
    # macOS installs the signed bundle, whole (:nounzip) because a stage would
    # step into it, and links bin/aterm to its executable. See docs/aos-cli.md.
    if OS.mac?
      resource("aterm").stage do
        system "tar", "-xzf", Dir["*.tar.gz"].first, "-C", prefix
      end
      bin.install_symlink prefix/"Treehouse.app/Contents/MacOS/aterm"
    else
      resource("aterm").stage { bin.install Dir["aterm-*"].first => "aterm" }
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/aos version")
    assert_match version.to_s, shell_output("#{bin}/aoscompose version")
    assert_match version.to_s, shell_output("#{bin}/aoscomposed version")
    assert_match version.to_s, shell_output("#{bin}/aosguard --version")
    assert_match version.to_s, shell_output("#{bin}/aterm --version")
  end
end
