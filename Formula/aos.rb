class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.682.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.682.0/aos-darwin-arm64"
    sha256 "a65a06ea535efd3c961eac2e5a972440bac44b336594cdaa3541a1b9fadc12e3"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.682.0/aoscompose-darwin-arm64"
      sha256 "a65a06ea535efd3c961eac2e5a972440bac44b336594cdaa3541a1b9fadc12e3"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.682.0/aosguard-darwin-arm64"
      sha256 "1e160d9fff8919e283a1148e540c83a71adf4b437b8ca3421c95623cfb693925"
    end
    resource "aterm" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.682.0/aterm-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "38817dc43528d58a373dd8caab783c9dee2c779e00e8e3460da2527a00f8b61d"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.682.0/aos-linux-amd64"
      sha256 "c45bf5bf631a350fe21845d62f5493144448a7f9b3f6a231ed7ca9a1b1231f29"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.682.0/aoscompose-linux-amd64"
        sha256 "c45bf5bf631a350fe21845d62f5493144448a7f9b3f6a231ed7ca9a1b1231f29"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.682.0/aosguard-linux-amd64"
        sha256 "8574685e9f13da291a428985b808b1d6e37b214385695131bea66a8dc2f1bf16"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.682.0/aterm-linux-amd64"
        sha256 "323f97cd1a8121ace7eefb872d7554a2e44292c0635459382661f244a0c70227"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.682.0/aos-linux-arm64"
      sha256 "66d928777d15972b7b7edb8f59e2c3382b6d5a374809813040c85c2bef093d62"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.682.0/aoscompose-linux-arm64"
        sha256 "66d928777d15972b7b7edb8f59e2c3382b6d5a374809813040c85c2bef093d62"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.682.0/aosguard-linux-arm64"
        sha256 "f12e1ae616e3087364e005fed66fd4318f2b22271ee815c2ca6b0fd524a6aad2"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.682.0/aterm-linux-arm64"
        sha256 "f321639af9ffcd8726ecef47a4f7ad2b0776cb0565751cc937c40a7005fc0343"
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
