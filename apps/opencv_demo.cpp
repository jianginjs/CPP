#include <filesystem>
#include <iostream>

#include <opencv2/core.hpp>
#include <opencv2/imgcodecs.hpp>
#include <opencv2/imgproc.hpp>

int main() {
    namespace fs = std::filesystem;

    const fs::path output_dir = "output";
    fs::create_directories(output_dir);

    cv::Mat canvas(480, 640, CV_8UC3, cv::Scalar(242, 245, 247));

    cv::rectangle(canvas, cv::Rect(40, 40, 560, 400), cv::Scalar(40, 60, 80), 3);
    cv::circle(canvas, cv::Point(160, 150), 70, cv::Scalar(50, 140, 220), cv::FILLED);
    cv::circle(canvas, cv::Point(470, 320), 90, cv::Scalar(90, 190, 120), 6);
    cv::line(canvas, cv::Point(80, 360), cv::Point(560, 110), cv::Scalar(220, 90, 90), 5);

    cv::putText(canvas, "OpenCV via Conan", cv::Point(95, 250), cv::FONT_HERSHEY_SIMPLEX, 1.1,
                cv::Scalar(30, 30, 30), 2, cv::LINE_AA);

    cv::Mat gray;
    cv::Mat edges;
    cv::cvtColor(canvas, gray, cv::COLOR_BGR2GRAY);
    cv::Canny(gray, edges, 80.0, 160.0);

    const fs::path color_path = output_dir / "opencv_demo.png";
    const fs::path edges_path = output_dir / "opencv_edges.png";

    const bool saved_color = cv::imwrite(color_path.string(), canvas);
    const bool saved_edges = cv::imwrite(edges_path.string(), edges);

    if (!saved_color || !saved_edges) {
        std::cerr << "failed to write output images\n";
        return 1;
    }

    std::cout << "generated: " << color_path << '\n';
    std::cout << "generated: " << edges_path << '\n';
    return 0;
}