class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1075.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1075.0/aos-darwin-arm64"
    sha256 "d0dd048556106fd5c28d9ed2a3efdaa025637aafe9653c8b9c15cd5654526579"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1075.0/aoscompose-darwin-arm64"
      sha256 "d0dd048556106fd5c28d9ed2a3efdaa025637aafe9653c8b9c15cd5654526579"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1075.0/aosguard-darwin-arm64"
      sha256 "a2e89e32b59d56bbea182e966361845860c83ab39a465b1bfb37a4399efd8516"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1075.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "db0040c4ffc034a9056067e7ed4894925060858f1a697e858b334253c909ff7f"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1075.0/aos-linux-amd64"
      sha256 "ccf49b246a8e06b86c94bb979d65c74d38205b25da03242b42893aa96cc8af29"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1075.0/aoscompose-linux-amd64"
        sha256 "ccf49b246a8e06b86c94bb979d65c74d38205b25da03242b42893aa96cc8af29"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1075.0/aosguard-linux-amd64"
        sha256 "269fc9f25e0530b4f6a9ad037b83ef70779bb491a39f6e6bff4a7d36292b7c88"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1075.0/treehouse-linux-amd64"
        sha256 "472d4e2589bba2eaf2b03a15e9a4f3356186af505aa19e9195b5f21939825364"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1075.0/aos-linux-arm64"
      sha256 "98bd65bd55219ed6499398084308b248616651f7c256c3a150b8dbee6149ee33"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1075.0/aoscompose-linux-arm64"
        sha256 "98bd65bd55219ed6499398084308b248616651f7c256c3a150b8dbee6149ee33"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1075.0/aosguard-linux-arm64"
        sha256 "4aaf7be94f06f287e91112d45308619fff39b756d73d818d820d8a05f690077b"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1075.0/treehouse-linux-arm64"
        sha256 "339aae764bf48965aac6dab0dd7bfbda061f11cfeac970e0f5aae5c54cb5cdaf"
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
