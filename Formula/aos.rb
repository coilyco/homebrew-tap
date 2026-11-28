class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.677.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.677.0/aos-darwin-arm64"
    sha256 "e5229796a18035ad9ce37dd00209b25c59e6fb1b2f95c98329eb4dbfa1fcca5f"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.677.0/aoscompose-darwin-arm64"
      sha256 "e5229796a18035ad9ce37dd00209b25c59e6fb1b2f95c98329eb4dbfa1fcca5f"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.677.0/aosguard-darwin-arm64"
      sha256 "70a51cd962a34d6249c0b6ee80052ff769a86dc47f239c19b9b4621505ca2d88"
    end
    resource "aterm" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.677.0/aterm-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "c1668e6aa1ad2003fdf6a5d6f51690530ab16ed9c8c8e6d9237cbcb77de0500f"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.677.0/aos-linux-amd64"
      sha256 "018a4a7cc8916a735f6f417a1c9edfeddb0b9dde4f6b7369b5b110f2c29b778f"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.677.0/aoscompose-linux-amd64"
        sha256 "018a4a7cc8916a735f6f417a1c9edfeddb0b9dde4f6b7369b5b110f2c29b778f"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.677.0/aosguard-linux-amd64"
        sha256 "590ea8a592ff3b61483588c721d84b8d447e042136d99907269df3684f598469"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.677.0/aterm-linux-amd64"
        sha256 "3a68c5c58f611b6dddd4d1764337b63f5b460bf7db68ad9a8b9e6b7b962897f1"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.677.0/aos-linux-arm64"
      sha256 "5dd0918d73841545b9db75e3f582a72c526d08e7a94b80ab9c561f8c73336147"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.677.0/aoscompose-linux-arm64"
        sha256 "5dd0918d73841545b9db75e3f582a72c526d08e7a94b80ab9c561f8c73336147"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.677.0/aosguard-linux-arm64"
        sha256 "4aa6f0ae49728cfbbc4a6cfb099b79c5cd65ae913b384c88923d17a923d3ac98"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.677.0/aterm-linux-arm64"
        sha256 "5c157af3f5c57aae2cc09e8af8e69d0bfa3fc388fb85fb06f2c3591bb2fa687a"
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
