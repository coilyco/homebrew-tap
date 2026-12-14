class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.893.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.893.0/aos-darwin-arm64"
    sha256 "e0ccab3061d0155d4e11b5242fb14b096605918599c7fdbb1e982439306f88d4"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.893.0/aoscompose-darwin-arm64"
      sha256 "e0ccab3061d0155d4e11b5242fb14b096605918599c7fdbb1e982439306f88d4"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.893.0/aosguard-darwin-arm64"
      sha256 "b2f1ad803f483ca2f8adb2c43c74f14c26d18522b72269e4dfb23e0485f6af50"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.893.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "4dc68055951db6b10fd3d87623df7d87264ab3340b9061ced5ac0a93d08486c8"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.893.0/aos-linux-amd64"
      sha256 "c41445bfa6c0d956a1532b6bd8cb7475373bf4d26b37bb0b11ca841f3b84bdcf"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.893.0/aoscompose-linux-amd64"
        sha256 "c41445bfa6c0d956a1532b6bd8cb7475373bf4d26b37bb0b11ca841f3b84bdcf"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.893.0/aosguard-linux-amd64"
        sha256 "df95258aeaaf88a78d59dd0fe088783922b8a1f25c3d62bd88229dfb90bdaa06"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.893.0/treehouse-linux-amd64"
        sha256 "113a6ce6dfdfc2b5d0a5798fe844a1ecb8a183bacf407cbd17f6d760b7fa3ecc"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.893.0/aos-linux-arm64"
      sha256 "2c5e4de1518267ef7287625fef6fe5f5e6dbfcbd38b997dbed5c708d4ca675d9"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.893.0/aoscompose-linux-arm64"
        sha256 "2c5e4de1518267ef7287625fef6fe5f5e6dbfcbd38b997dbed5c708d4ca675d9"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.893.0/aosguard-linux-arm64"
        sha256 "f42da55f1e8dc6b18d28cbe41b867168441918f957b08ee2b2f4180387ec1099"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.893.0/treehouse-linux-arm64"
        sha256 "924383c6834a31a7ede5aac3d28a277a38b88cbaad70d203c54caa23032b1dfc"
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
