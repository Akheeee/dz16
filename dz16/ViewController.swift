//
//  ViewController.swift
//  dz16
//
//  Created by Akhmed Mongush on 22/02/2026.
//

import UIKit

class ViewController: UIViewController {
    
    private var circle: UIView?

    override func viewDidLoad() {
        super.viewDidLoad()
        setupViewProperties()
        setupGestureRecognizers()
    }

    private func setupViewProperties() {
        view.backgroundColor = .systemBackground
    }
    
    private func setupGestureRecognizers() {
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(handleTap(_:)))
        view.addGestureRecognizer(tapGesture)
        
        let swipeUp = UISwipeGestureRecognizer(target: self, action: #selector(handleSwipe(_:)))
        swipeUp.direction = .up
        view.addGestureRecognizer(swipeUp)
        
        let swipeDown = UISwipeGestureRecognizer(target: self, action: #selector(handleSwipe(_:)))
        swipeDown.direction = .down
        view.addGestureRecognizer(swipeDown)
        
        let swipeLeft = UISwipeGestureRecognizer(target: self, action: #selector(handleSwipe(_:)))
        swipeLeft.direction = .left
        view.addGestureRecognizer(swipeLeft)
        
        let swipeRight = UISwipeGestureRecognizer(target: self, action: #selector(handleSwipe(_:)))
        swipeRight.direction = .right
        view.addGestureRecognizer(swipeRight)
        
        let panGesture = UIPanGestureRecognizer(target: self, action: #selector(handlePan(_:)))
        view.addGestureRecognizer(panGesture)
    }

    private func createCircle(at location: CGPoint) {
        circle?.removeFromSuperview()
        
        let newCircle = UIView()
        newCircle.translatesAutoresizingMaskIntoConstraints = false
        newCircle.backgroundColor = .systemPink
        newCircle.layer.cornerRadius = 50
        newCircle.isUserInteractionEnabled = false
        view.addSubview(newCircle)
        
        let constrainedLocation = constrainPointToBounds(location, circleSize: 100)
        
        NSLayoutConstraint.activate([
            newCircle.centerXAnchor.constraint(equalTo: view.leadingAnchor, constant: constrainedLocation.x),
            newCircle.centerYAnchor.constraint(equalTo: view.topAnchor, constant: constrainedLocation.y),
            newCircle.widthAnchor.constraint(equalToConstant: 100),
            newCircle.heightAnchor.constraint(equalToConstant: 100)
        ])
        
        circle = newCircle
        
        newCircle.transform = CGAffineTransform(scaleX: 0.1, y: 0.1)
        UIView.animate(withDuration: 0.3) { [weak self] in
            guard self != nil else { return }
            newCircle.transform = .identity
        }
    }
    
    private func constrainPointToBounds(_ point: CGPoint, circleSize: CGFloat) -> CGPoint {
        let radius = circleSize / 2
        let minX = radius
        let maxX = view.bounds.width - radius
        let minY = radius
        let maxY = view.bounds.height - radius
        
        var constrainedPoint = point
        constrainedPoint.x = max(minX, min(maxX, point.x))
        constrainedPoint.y = max(minY, min(maxY, point.y))
        
        return constrainedPoint
    }
    
    private func moveCircle(to location: CGPoint) {
        guard let circle = circle else { return }
                let constrainedLocation = constrainPointToBounds(location, circleSize: 100)
        
        UIView.animate(withDuration: 0.1) { [weak self] in
            guard let self = self else { return }
            NSLayoutConstraint.deactivate(circle.constraints)
            NSLayoutConstraint.activate([
                circle.centerXAnchor.constraint(equalTo: self.view.leadingAnchor, constant: constrainedLocation.x),
                circle.centerYAnchor.constraint(equalTo: self.view.topAnchor, constant: constrainedLocation.y),
                circle.widthAnchor.constraint(equalToConstant: 100),
                circle.heightAnchor.constraint(equalToConstant: 100)
            ])
            self.view.layoutIfNeeded()
        }
    }
    
    private func removeCircle() {
        guard let circle = circle else { return }
        
        UIView.animate(withDuration: 0.3, animations: { [weak self] in
            guard self != nil else { return }
            circle.transform = CGAffineTransform(scaleX: 0.1, y: 0.1)
            circle.alpha = 0
        }) { [weak self] _ in
            guard let self = self else { return }
            circle.removeFromSuperview()
            self.circle = nil
        }
    }

    @objc private func handleTap(_ gesture: UITapGestureRecognizer) {
        let location = gesture.location(in: view)
        
        if let circle = circle {
            if circle.frame.contains(location) {
                removeCircle()
            } else {
                createCircle(at: location)
            }
        } else {
            createCircle(at: location)
        }
    }
    
    @objc private func handleSwipe(_ gesture: UISwipeGestureRecognizer) {
        guard let circle = circle else { return }
        
        var newCenter = circle.center
        let moveDistance: CGFloat = 100
        
        switch gesture.direction {
        case .up:
            newCenter.y -= moveDistance
        case .down:
            newCenter.y += moveDistance
        case .left:
            newCenter.x -= moveDistance
        case .right:
            newCenter.x += moveDistance
        default:
            break
        }
        
        let radius: CGFloat = 50
        newCenter.x = max(radius, min(view.bounds.width - radius, newCenter.x))
        newCenter.y = max(radius, min(view.bounds.height - radius, newCenter.y))
        
        UIView.animate(withDuration: 0.3) { [weak self] in
            guard self != nil else { return }
            circle.center = newCenter
        }
    }
    
    @objc private func handlePan(_ gesture: UIPanGestureRecognizer) {
        let location = gesture.location(in: view)
        
        switch gesture.state {
        case .began:
            if let circle = circle, circle.frame.contains(location) {
                UIView.animate(withDuration: 0.2) { [weak self] in
                    guard self != nil else { return }
                    circle.transform = CGAffineTransform(scaleX: 1.2, y: 1.2)
                    circle.alpha = 0.8
                }
            } else {
                gesture.isEnabled = false
                gesture.isEnabled = true
            }
            
        case .changed:
            guard let circle = circle else { return }
            
            let radius: CGFloat = 50
            var constrainedLocation = location
            constrainedLocation.x = max(radius, min(view.bounds.width - radius, location.x))
            constrainedLocation.y = max(radius, min(view.bounds.height - radius, location.y))
            
            circle.center = constrainedLocation
            
        case .ended, .cancelled:
            guard let circle = circle else { return }
            
            UIView.animate(withDuration: 0.2) { [weak self] in
                guard self != nil else { return }
                circle.transform = .identity
                circle.alpha = 1.0
            }
            
        default:
            break
        }
    }
}
