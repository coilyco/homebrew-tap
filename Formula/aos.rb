class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.739.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.739.0/aos-darwin-arm64"
    sha256 "eb29fe4a3dbd180e3c88837ac3a2663e7fa71d65648b83173b3ebf7d24417a99"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.739.0/aoscompose-darwin-arm64"
      sha256 "eb29fe4a3dbd180e3c88837ac3a2663e7fa71d65648b83173b3ebf7d24417a99"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.739.0/aosguard-darwin-arm64"
      sha256 "721c38f176d807af21d5048da986456df15a81724326bd1a261b0e5c22397ab5"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.739.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "75ad44f3fbd9d7f1e08b1b4504b8fcef393f16493d5947ae4c6d465421ebb8fd"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.739.0/aos-linux-amd64"
      sha256 "0bbd3c9130d1789ff10711110288765f0ee54a170af3eb6e03305c114b9ec98c"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.739.0/aoscompose-linux-amd64"
        sha256 "0bbd3c9130d1789ff10711110288765f0ee54a170af3eb6e03305c114b9ec98c"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.739.0/aosguard-linux-amd64"
        sha256 "6262ed3b6eda9395fad7308e86cb77eec654a70857f39c92612020fd467c8658"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.739.0/treehouse-linux-amd64"
        sha256 "0da9e177ab02bb6420e6a103b85db9c88461119d39e7f9b631dd13309584263b"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.739.0/aos-linux-arm64"
      sha256 "050ed2e5c88572ac01baff78fa89b7905de6857fe599be7096e7e3f25f1eab26"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.739.0/aoscompose-linux-arm64"
        sha256 "050ed2e5c88572ac01baff78fa89b7905de6857fe599be7096e7e3f25f1eab26"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.739.0/aosguard-linux-arm64"
        sha256 "8cad9ce14ec95ebd4d95886414deb493d28e64fa20d8627d3a3e2ab752b55f7a"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.739.0/treehouse-linux-arm64"
        sha256 "0227aaaa913c2183292038f3f4ac5e8731004273c292573354382b5e4f1572d0"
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
