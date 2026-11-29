class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.697.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.697.0/aos-darwin-arm64"
    sha256 "e254617b6a2c7be40d2d72fb08f3e0f41cf58de49608688213a354d3f0d92d44"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.697.0/aoscompose-darwin-arm64"
      sha256 "e254617b6a2c7be40d2d72fb08f3e0f41cf58de49608688213a354d3f0d92d44"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.697.0/aosguard-darwin-arm64"
      sha256 "df7facd979a8b83d08a04134e62d7c2c0e044a82d18930cb498e64ca2808ea8d"
    end
    resource "aterm" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.697.0/aterm-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "5b6a4d1014b1e3ca1728ef4d8388a30e3e3523b2669a5720362ed9adb8ccc32b"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.697.0/aos-linux-amd64"
      sha256 "4ab7f69ab3e0d9104ec2d3c53808a9fbdb8bf07f31e0f173a8e1cfb5d339e0b4"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.697.0/aoscompose-linux-amd64"
        sha256 "4ab7f69ab3e0d9104ec2d3c53808a9fbdb8bf07f31e0f173a8e1cfb5d339e0b4"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.697.0/aosguard-linux-amd64"
        sha256 "b20c2ab525311fcfbf05ca8b2b2aad450482336e64560dbf3bce8e800d88b6c2"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.697.0/aterm-linux-amd64"
        sha256 "6d4c8b590db53fbb47d2353c50b937317f21130c19d2cf01856fc9cfe305cce9"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.697.0/aos-linux-arm64"
      sha256 "f590dfb734416b88d0a919a51d6675be8d8d8f9547972a726657c82af569989b"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.697.0/aoscompose-linux-arm64"
        sha256 "f590dfb734416b88d0a919a51d6675be8d8d8f9547972a726657c82af569989b"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.697.0/aosguard-linux-arm64"
        sha256 "4df4d7a9c0f2c7c17a614337784c9be32912a6093a5fbf8763800a9de95e561d"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.697.0/aterm-linux-arm64"
        sha256 "2457892d35cae5071953c8990f2b38cc69928b590b33e5675c723e31ab201840"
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
