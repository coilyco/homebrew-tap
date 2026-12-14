class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.868.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.868.0/aos-darwin-arm64"
    sha256 "fd3d460f6acdb9f0892bc9a79d924297217f9387b7c0ae1e8b960767ed35d872"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.868.0/aoscompose-darwin-arm64"
      sha256 "fd3d460f6acdb9f0892bc9a79d924297217f9387b7c0ae1e8b960767ed35d872"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.868.0/aosguard-darwin-arm64"
      sha256 "7b6530812692f87bbcb8225f0bd651c3d04468ce7ccd0b8b90ede589a2efe95f"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.868.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "0dfe194f2c6cc6c943aabf51880059412730bb1103adf04af39dbeaba89d3f7e"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.868.0/aos-linux-amd64"
      sha256 "1ba875a5efb1e060581fde99a126af24d6fae40dd79a11be37c88c9ef5ae15a6"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.868.0/aoscompose-linux-amd64"
        sha256 "1ba875a5efb1e060581fde99a126af24d6fae40dd79a11be37c88c9ef5ae15a6"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.868.0/aosguard-linux-amd64"
        sha256 "1fcd7847a4b6c8104038494a6015fc33b6dce1ca542f4e47da1a41ac798060c1"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.868.0/treehouse-linux-amd64"
        sha256 "c54c6d67b0b855dfde8939d9775880330918b8eed26979c4be9808caa9a19e02"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.868.0/aos-linux-arm64"
      sha256 "16d6b879ff1644c201e5c7eb06d2372767db0476cbd83d51a5628ba5d67b0c50"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.868.0/aoscompose-linux-arm64"
        sha256 "16d6b879ff1644c201e5c7eb06d2372767db0476cbd83d51a5628ba5d67b0c50"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.868.0/aosguard-linux-arm64"
        sha256 "d11aefc6bb88aa6d45076ec5158afa42d2217abc715e2cbdecb064aa580e774a"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.868.0/treehouse-linux-arm64"
        sha256 "4a0ea7f674b81ae04e0b0edaa41d24934a59ddbcbac7cfdad246d6391eb3b7a7"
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
